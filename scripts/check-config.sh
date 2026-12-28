#!/bin/bash
# check-config.sh — defconfig 后核对种子 config 里的包是否真的被选上。
# OpenWrt 在 feed 缺包时会静默丢弃 CONFIG_PACKAGE_x=y，这里把丢弃清单打出来。
# 用法: check-config.sh [openwrt/.config]   （种子清单读 config/x86_64.config）
set -u
FINAL="${1:-.config}"
SEED="$(dirname "$0")/../config/x86_64.config"
[ -f "$SEED" ] || SEED="config/x86_64.config"

missing=0
while IFS= read -r line; do
	case "$line" in
		CONFIG_PACKAGE_*=y)
			pkg="${line%%=*}"
			if ! grep -q "^${pkg}=y" "$FINAL"; then
				echo "MISSING: $pkg （feed 中不存在或依赖不满足，被 defconfig 丢弃）"
				missing=$((missing + 1))
			fi
			;;
	esac
done < "$SEED"

if [ "$missing" -gt 0 ]; then
	echo "::warning::共 $missing 个包未选上，见上方 MISSING 清单，查 docs/package-check.md"
else
	echo "全部种子包均已选上"
fi
exit 0
