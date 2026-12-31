#!/bin/bash
# 只取 x86-64 所需的三个 APK，不运行第三方插件安装脚本。
set -euo pipefail
revision=3afe3eff1c59757d41df99496ec808a86518ce25
base="https://raw.githubusercontent.com/wukongdaily/apk/$revision/run/x86/lucky"
mkdir -p packages
fetch_lucky_apk() {
    local name=$1 digest=$2
    curl -fsSL --retry 3 "$base/$name" -o "packages/$name"
    printf '%s  %s\n' "$digest" "packages/$name" | sha256sum -c -
}
fetch_lucky_apk lucky-2.27.2-r1.apk 852ef9f77e991772f7d41154a1d41e5f20142ca10808a36ef5af19e008c1257b
fetch_lucky_apk luci-app-lucky-3.0.3-r15.apk a205d32cd33d6b660e322f14627dd7cd1c68bb4f761dcf808937ce8a8644830b
fetch_lucky_apk luci-i18n-lucky-zh-cn-26.021.55893~28c17bc.apk c3d424234c866416b41a249b8907111a5892dcbd534acc25922bf309aa60b692
