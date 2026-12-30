#!/bin/bash
# ImageBuilder 24.10 使用 IPK，25.12 使用 APK。两者共用 x86-64 内核和规则文件。
set -eo pipefail
case "$1" in
    ipk) client_pattern='luci-app-openclash_.*_all\.ipk' ;;
    apk) client_pattern='luci-app-openclash-.*\.apk' ;;
    *) echo "未知软件包格式: $1" >&2; exit 1 ;;
esac

# 工作流在宿主机获取公开的发布信息，不将 GitHub 令牌传入容器。
download_asset() {
    local repo=$1 release=$2 pattern=$3 dest=$4
    local metadata="shell/${repo##*/}.json" asset url digest
    if [ ! -s "$metadata" ]; then
        metadata="/tmp/${repo##*/}.json"
        curl -fsSL --retry 3 "https://api.github.com/repos/$repo/releases/$release" -o "$metadata"
    fi
    asset=$(python3 -c 'import json, re, sys
item, = (a for a in json.load(sys.stdin)["assets"] if re.fullmatch(sys.argv[1], a["name"]))
print(item["browser_download_url"], item.get("digest") or "")' "$pattern" < "$metadata")
    read -r url digest <<< "$asset"
    if [ -d "$dest" ]; then
        dest="$dest/${url##*/}"
    fi
    echo "下载 ${url##*/}"
    curl -fsSL --retry 3 "$url" -o "$dest"
    test -s "$dest"
    if [[ $digest == sha256:* ]]; then
        printf '%s  %s\n' "${digest#sha256:}" "$dest" | sha256sum -c -
    fi
}

mkdir -p files/etc/openclash/core packages
# Smart 的文件名随每次预发布变化，精确匹配 x86-64 v3，另保留通用 v1 内核。
download_asset vernesong/mihomo tags/Prerelease-Alpha 'mihomo-linux-amd64-v3-alpha-smart-[0-9a-f]+\.gz' /tmp/clash-smart.gz
gzip -dc /tmp/clash-smart.gz > files/etc/openclash/core/clash_meta
curl -fsSL --retry 3 https://raw.githubusercontent.com/vernesong/OpenClash/core/master/meta/clash-linux-amd64-v1.tar.gz -o /tmp/clash-meta.tar.gz
tar -xOzf /tmp/clash-meta.tar.gz > files/etc/openclash/core/clash_meta.no_smart
chmod +x files/etc/openclash/core/clash_meta{,.no_smart}
curl -fsSL --retry 3 https://github.com/vernesong/mihomo/releases/download/LightGBM-Model/Model-large.bin -o files/etc/openclash/Model.bin
curl -fsSL --retry 3 https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geoip.dat -o files/etc/openclash/GeoIP.dat
curl -fsSL --retry 3 https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat -o files/etc/openclash/GeoSite.dat
download_asset vernesong/OpenClash latest "$client_pattern" packages
for asset in files/etc/openclash/{core/clash_meta,core/clash_meta.no_smart,Model.bin,GeoIP.dat,GeoSite.dat}; do
    test -s "$asset" || { echo "下载文件为空: $asset" >&2; exit 1; }
done
