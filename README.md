# openwrtplus

huan 的 x86 软路由（Intel J4125）自编译固件：ImmortalWrt 25.12 x86_64，
GitHub Actions 云编译。一个功能只留一个插件，清单与取舍见
`docs/package-check.md`。仓库不含任何节点、订阅、密码或公网 IP。

## 编译

1. 推代码到本仓库（改 `config/`、`scripts/`、`files/` 会自动触发），
   或在 Actions 页手动运行 **Build OpenWrt Firmware**。
2. workflow 文件在 `.github/workflows/build.yml`；若推送工具没有
   workflow 写权限，仓库根目录的 `build.yml` 是同一份副本，
   在 GitHub 网页上新建 `.github/workflows/build.yml` 粘贴即可。
3. 编译完成在 Actions 运行页下载 artifact：
   `*combined-efi.img.gz`（固件）、`*.manifest`（包清单）、
   `sha256sums.txt`（校验）。失败时下载 `build-log-*` 看日志。

本地编译（可选）：克隆 immortalwrt `openwrt-25.12` 分支，依次执行
`scripts/diy-part1.sh` → `./scripts/feeds update -a && ./scripts/feeds install -a`
→ 复制 `config/x86_64.config` 为 `.config` → `scripts/diy-part2.sh`
→ `make defconfig && make -j$(nproc)`。

## 刷机顺序（清空重装，不保留旧配置）

1. **先备份**：旧系统 LuCI 系统备份（PassWall 节点、DDNS、Samba 配置）、
   Docker 数据目录（如 `/opt/openlist/data`）整目录、PPPoE/DDNS 账号密钥
   记在自己手里；旧硬盘或整盘镜像留一份可回退。
2. **U 盘试启动**：固件写 U 盘先启动，确认所有网口识别、能进 LuCI，
   再写正式硬盘。不要一上来覆盖唯一系统盘。
3. 写盘后首次开机，LAN 预填 `192.168.2.1`（只是初始值，
   「网络 → 接口」里可改成任意网段；改完同步
   「网络 → 防泄漏严格模式」的受保护网段）。

## 首次配置顺序

1. WAN 拨号（PPPoE 账号）→ 确认能上网。
2. LAN 网段/DHCP 按自己规划设定。
3. **软件源验收**（见下）——先确认源好用，再装任何东西。
4. PassWall：填节点与分流（代理段/直连段、OneDrive 等直连名单、
   Claude 固定节点），验证延迟与出口 IP。
5. 防泄漏严格模式：确认受保护网段与 LAN 一致，模拟节点断开验证
   境外断、局域网通（方法见 `docs/strictmode.md`）。
6. Docker：数据目录挂到数据分区，恢复 openlistplus 容器与数据。
7. Samba 共享、DDNS、UPnP（映射端口限制高位段）、SQM（按宽带速率填）。
8. AdGuard Home 最后再接入 DNS 链（基础网络与分流验证完之后）；
   UU 加速器、IPTV 助手默认不启用，用时再开。
9. 全部验证（上网/代理/共享/Docker/游戏 NAT）后再删旧备份。

## 软件源验收

25.12 包管理器是 apk（不是 opkg）。首次开机联网后：

```sh
apk update        # 应一次成功，无 404/签名错误
apk search htop   # 能搜到包
```

LuCI「系统 → 软件包」能搜能装即合格。源慢时切中科大镜像：
`switch-apk-mirror ustc && apk update`；切回官方：
`switch-apk-mirror official`。
不要混装 24.10 的旧包（opkg 时代的 .ipk 在本固件装不了）。

## 目录说明

| 路径 | 内容 |
|---|---|
| `.github/workflows/build.yml` | 云编译 workflow（根目录 `build.yml` 为手动添加用副本） |
| `config/x86_64.config` | 种子 config（defconfig 展开） |
| `scripts/diy-part1.sh` | feeds 前：追加 PassWall / iStore feed |
| `scripts/diy-part2.sh` | 编译前：套用 files/ overlay 与镜像源备选 |
| `scripts/check-config.sh` | CI 中列出被 defconfig 静默丢弃的包 |
| `files/` | 打进固件的 overlay（严格模式、首次开机默认设置） |
| `docs/strictmode.md` | 防泄漏严格模式原理与验证 |
| `docs/package-check.md` | 包名核对清单（哪些在哪个 feed、缺失与替代） |
