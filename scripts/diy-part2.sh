#!/bin/bash
# diy-part2.sh — feeds install 之后、编译之前执行：套用 overlay 与默认设置
# 在 ImmortalWrt 源码目录内运行，$GITHUB_WORKSPACE 指向本仓库

set -e
WS="${GITHUB_WORKSPACE:-$(cd "$(dirname "$0")/.." && pwd)}"

# 1. files/ overlay（严格模式、uci-defaults、LuCI 页）打进固件
mkdir -p files
cp -a "$WS/files/." files/
chmod +x files/etc/init.d/strictmode files/usr/sbin/strictmode-apply \
	files/etc/uci-defaults/99-openwrtplus

# 2. apk 软件源：构建系统自动生成 distfeeds.list（带签名密钥，
#    大陆默认前缀 mirrors.vsean.net/openwrt）。这里只放一个换源脚本，
#    官方源慢时在路由器上跑 switch-apk-mirror ustc 切中科大镜像，
#    switch-apk-mirror official 切回。原理是替换 distfeeds.list 的域名前缀，
#    路径部分不动（USTC 官方帮助页给的方法）。
mkdir -p files/usr/sbin
cat > files/usr/sbin/switch-apk-mirror <<'EOS'
#!/bin/sh
# switch-apk-mirror [ustc|official] — 切换 apk 软件源镜像前缀
LIST=/etc/apk/repositories.d/distfeeds.list
case "$1" in
	ustc)
		sed -i.bak -e 's,https://mirrors\.vsean\.net/openwrt,https://mirrors.ustc.edu.cn/immortalwrt,g' \
			-e 's,https://downloads\.immortalwrt\.org,https://mirrors.ustc.edu.cn/immortalwrt,g' "$LIST"
		uci -q set system.@imm_init[0].apk_mirror='https://mirrors.ustc.edu.cn/immortalwrt' 2>/dev/null
		;;
	official)
		sed -i.bak -e 's,https://mirrors\.ustc\.edu\.cn/immortalwrt,https://downloads.immortalwrt.org,g' "$LIST"
		uci -q delete system.@imm_init[0].apk_mirror 2>/dev/null
		;;
	*)
		echo "usage: $0 [ustc|official]" >&2; exit 1 ;;
esac
uci -q commit system 2>/dev/null
cat "$LIST"
echo "已切换，运行 apk update 验证"
EOS
chmod +x files/usr/sbin/switch-apk-mirror

echo "diy-part2 done"
find files -type f | sort
