#!/bin/sh
# ImageBuilder 已禁用 mwan3 自启。保留软件包自带的策略模板，默认不监测任何线路。
# 不新增 network.wanb，不修改主线跃点、网桥或物理端口。
for iface in wan wanb wan6 wanb6; do
    if [ "$(uci -q get "mwan3.$iface")" = interface ]; then
        uci set "mwan3.$iface.enabled=0"
    fi
done
uci commit mwan3

# 99-custom.sh 放开了 WAN 入站。初始 root 密码为空，恢复 WAN 区的保护。
if [ "$(uci -q get firewall.@zone[1].name)" = wan ]; then
    uci set firewall.@zone[1].input='REJECT'
    uci commit firewall
fi
exit 0
