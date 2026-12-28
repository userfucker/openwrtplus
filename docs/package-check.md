# 包名核对清单（ImmortalWrt 25.12）

核对方法：直接读 `immortalwrt/immortalwrt`、`immortalwrt/packages`、
`immortalwrt/luci` 三仓 `openwrt-25.12` 分支目录与 Makefile。
该分支 `feeds.conf.default` 只有 packages / luci / routing / telephony /
video 五个 feed。下面标 ✅ 的都在默认 feed 或主仓内，不加第三方 feed。

## 核心插件

| 包 | 结果 | 位置/备注 |
|---|---|---|
| luci-app-passwall | ✅ | luci feed `applications/luci-app-passwall`，自带，不需要 PassWall feed |
| xray-core / sing-box / chinadns-ng | ✅ | packages feed `net/` |
| dockerd / docker / docker-compose | ✅ | packages feed `utils/`（已拆独立目录） |
| luci-app-dockerman | ✅ | luci feed，架构限定含 x86_64 |
| luci-app-sqm / sqm-scripts | ✅ | luci / packages feed |
| luci-proto-wireguard / wireguard-tools | ✅ | luci feed / 主仓 |
| luci-app-ddns / ddns-scripts | ✅ | luci / packages feed |
| luci-app-wol / etherwake | ✅ | luci / packages feed |
| luci-app-nlbwmon / nlbwmon | ✅ | luci / packages feed |
| luci-app-samba4 / samba4-server | ✅ | luci feed / packages `net/samba4` 子包 |
| luci-app-upnp / miniupnpd-nftables | ✅ | luci feed / packages `net/miniupnpd` 子包（fw4 选 nftables 版） |
| socat | ✅ | packages feed `net/socat` |
| luci-app-socat | ❌ 不在 feed | 外部有 kenzok8/small-package、linkease/istore-packages。处理：只装 socat 本体，LuCI 界面装机后从 iStore 补；不为一个界面引入整仓 feed（同名包覆盖风险） |
| luci-app-frpc / frpc / luci-app-frps / frps | ✅ | luci feed / packages `net/frp` 子包 |
| luci-app-store（iStore） | ⚠️ 外部 feed | linkease/istore 官方仓，diy-part1 按其 README 加 `src-git istore https://github.com/linkease/istore;main`；对 25.12/apk 的兼容性未实测，CI 的 check-config 会报告是否选上 |
| luci-app-diskman | ✅ | luci feed 自带 |
| luci-app-ttyd / ttyd | ✅ | luci / packages feed |
| luci-app-fileassistant | ❌ 不在 feed | 外部有 kenzok8、istore-packages。处理：用 feed 内的 `luci-app-filebrowser-go` 替代（功能同为网页文件管理）；想要原版装机后 iStore 里装 |
| luci-app-autoreboot | ✅ | luci feed |
| luci-app-acme | ✅ | luci feed，依赖虚拟包 acme |
| acme | ⚠️ 虚拟包 | 实际包名 `acme-acmesh`（PROVIDES acme）+ `acme-common`，config 已按实际名写 |
| luci-theme-argon | ✅ | luci feed `themes/` |
| luci-app-argon-config | ❌ 不在 feed | 上游 jerrykuku 仓 compat 子目录。处理：不装配置界面，uci-defaults 直接写 argon 深色配置 |
| wsdd2 | ✅ | packages feed `net/wsdd2` |
| block-mount | ✅ | 主仓 fstools 子包 |
| kmod-usb-storage(-uas) | ✅ | 主仓 usb.mk |
| kmod-fs-ntfs3 / ntfs-3g | ✅ | 主仓 fs.mk / packages utils（二选一即可，两个都留体积不大） |
| kmod-fs-exfat | ✅ | 主仓 fs.mk |
| avahi-daemon | ✅ | packages `libs/avahi` 子包 |
| luci-app-avahi | ❌ 基本不存在 | 只有个人小仓。处理：只装 avahi-daemon，手改 `/etc/avahi/` 开 reflector |

## 可选插件与工具

| 包 | 结果 | 位置/备注 |
|---|---|---|
| luci-app-qbittorrent / qbittorrent | ✅ | luci / packages feed（5.2.4） |
| luci-app-uugamebooster / uugamebooster（UU加速器） | ❌ 不在 feed | lede 系插件，第三方 x86 分支以 ipk 为主、25.12 apk 未验证。处理：固件不带，装机后从 iStore 补或手动装；不为它引入 lede 整仓 |
| luci-app-iptvhelper（IPTV助手） | ❌ 不在 feed | 第三方 riverscn/openwrt-iptvhelper。处理：用 feed 内的 udpxy + luci-app-udpxy（✅）覆盖组播转单播核心功能 |
| udpxy / luci-app-udpxy | ✅ | packages / luci feed |
| tailscale | ✅ | packages feed（1.106.4） |
| luci-app-tailscale | ⚠️ 改名 | 实际包名 `luci-app-tailscale-community`，config 已按此写 |
| luci-app-adguardhome / adguardhome | ✅ | luci / packages feed |
| luci-app-wechatpush（微信推送） | ✅ | luci feed（3.6.12） |
| luci-app-pushbot（全能推送） | ❌ 不在 feed | 第三方 zzsj0928/luci-app-pushbot，称支持 25.x 未实测。处理：固件不带，微信推送已覆盖掉线提醒；要全能推送装机后手动补 |
| curl / htop / tcpdump / iperf3 / smartmontools | ✅ | packages 或 base feed |
| ethtool-full / lsblk | ✅ | base feed |
| kmod-tcp-bbr / irqbalance / zram-swap | ✅ | 主仓 / packages / base feed |
| luci-app-cpufreq / cpufreq | ⚠️ 仅 ARM | x86_64 索引无此包。处理：不选，J4125 调频走内核 intel_pstate 默认策略 |
| kmod-nft-fullcone | ✅ 且默认装 | firewall4 内置 fullcone 补丁，uci-defaults 里开 `firewall.@defaults[0].fullcone=1`（LuCI 开关是否存在未验证） |
| 网卡驱动 igb/igc/e1000e/ixgbe/i40e/r8125/r8126 | ✅ 且默认装 | 25.12.1 x86 manifest 在列 |
| kmod-r8169 / kmod-mlx4-core / kmod-mlx5-core | ✅ 非默认 | kmods 索引有，config 显式选上 |
| kmod-nft-tproxy | ⚠️ 未直接核到 | 索引截断无法确认；PassWall 依赖它，若不存在 defconfig 会连带丢 passwall，CI check-config 会报警，第一次编译重点看 |
| luci-compat / xz-utils | ✅ | iStore 依赖：不选 xz-utils 时 luci-app-store 会被 Kconfig 静默隐藏，config 已补 |

## 软件源（已验证）

- 分支 `openwrt-25.12`，apk 包管理，源文件
  `/etc/apk/repositories.d/distfeeds.list`，构建系统自动生成并带签名密钥。
- 大陆默认源前缀 `https://mirrors.vsean.net/openwrt`；
  中科大镜像 `https://mirrors.ustc.edu.cn/immortalwrt` 已验证可用，
  换源 = 替换 distfeeds.list 域名前缀（固件内置 `switch-apk-mirror` 脚本）。
- 清华 TUNA 镜像现状未验证，不写死。

## 结论

- 绝大多数包 ImmortalWrt 25.12 自带，**不要**加 PassWall feed、
  kenzok8/small 等整仓 feed——同名包（chinadns-ng、docker 等）会
  覆盖官方 feed，版本关系不可控，是旧固件「源不好用」的同类坑。
- 唯一外部 feed 是 iStore 官方仓。
- 缺失的三个 LuCI 界面（socat / fileassistant / argon-config）都有
  上表处理方式，没有默默丢弃；装机后想补原版走 iStore。
- CI 里 `scripts/check-config.sh` 会在 defconfig 后列出所有被静默
  丢弃的种子包，第一次编译日志里重点看 MISSING 清单。
