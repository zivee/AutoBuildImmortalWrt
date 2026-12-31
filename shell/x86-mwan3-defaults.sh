#!/bin/sh
# 在 99-custom 设置主 WAN 和 LAN 后执行。保留 LAN 端口，第二条线路由用户在 LuCI 绑定。
if uci -q get network.wan >/dev/null && ! uci -q get network.wan.metric >/dev/null; then
    uci set network.wan.metric='10'
    uci commit network
fi

# 预置 DHCP 接口和不同的默认路由跃点，不指定 device，也不从 br-lan 移除端口。
# mwan3 自带 balanced、wan_wanb 和 wanb_wan 策略，wanb 取得地址后才参与路由。
if [ "$(uci -q get firewall.@zone[1].name)" = "wan" ]; then
    # 初始 root 密码为空，关闭上游默认放开的 WAN 入站。
    uci set firewall.@zone[1].input='REJECT'
    if ! uci -q get network.wanb >/dev/null; then
        uci set network.wanb=interface
        uci set network.wanb.proto='dhcp'
        uci set network.wanb.metric='20'
        uci add_list firewall.@zone[1].network='wanb'
        uci set mwan3.wanb.enabled='1'
        uci commit network
        uci commit mwan3
    fi
    uci commit firewall
fi
exit 0
