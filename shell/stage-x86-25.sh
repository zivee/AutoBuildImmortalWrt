#!/bin/bash
# 只发布 ImageBuilder 本次生成的 UEFI 镜像和对应清单。
set -euo pipefail
version=$1
dual_wan=$2
base="immortalwrt-$version-x86-64-generic"
target=bin/targets/x86/64
manifest="$target/$base.manifest"
image="$base-squashfs-combined-efi.img.gz"
test -s "$manifest" && test -s "$target/$image" || exit 1
(cd "$target" && awk -v name="$image" '$2 == name || $2 == "*" name' sha256sums | sha256sum -c -)

output=$base
if [ "$dual_wan" = true ]; then
    output="$base-mwan3"
    required=(mwan3 luci-app-mwan3 luci-i18n-mwan3-zh-cn
              lucky luci-app-lucky luci-i18n-lucky-zh-cn luci-app-openclash
              kmod-wireguard wireguard-tools luci-proto-wireguard
              ppp-mod-pppoe luci-proto-ppp ip-full iptables-nft ip6tables-nft ipset)
    for pkg in "${required[@]}"; do
        grep -q "^$pkg - " "$manifest" || {
            echo "缺少必装包 $pkg，停止发布" >&2
            exit 1
        }
    done
fi

mkdir -p release
cp "$target/$image" "release/$output-squashfs-combined-efi.img.gz"
cp "$manifest" "release/$output.manifest"
(cd release && sha256sum "$output-squashfs-combined-efi.img.gz" "$output.manifest" > SHA256SUMS)
