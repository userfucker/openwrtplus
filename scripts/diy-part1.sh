#!/bin/bash
# diy-part1.sh — feeds update 之前执行：追加第三方 feed
# 在 ImmortalWrt 源码目录内运行（workflow 调用，勿手动在路由器上跑）
#
# 核对结论（docs/package-check.md）：PassWall/Xray/sing-box/chinadns-ng、
# Docker、diskman、Argon 主题等都在 ImmortalWrt 25.12 默认 feed 内，
# 不需要 PassWall feed，也不要加 kenzok8/small 这类整仓 feed
# （大量同名包会覆盖官方 feed，版本关系不可控）。
# 唯一需要外部 feed 的是 iStore 本体。

set -e

# iStore（linkease 官方，README 给出的 feed 行；含 luci-app-store 及依赖）
grep -q '^src-git istore ' feeds.conf.default || \
	echo 'src-git istore https://github.com/linkease/istore;main' >> feeds.conf.default

echo "feeds.conf.default:"
cat feeds.conf.default
