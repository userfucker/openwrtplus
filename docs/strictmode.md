# 防泄漏严格模式（strictmode）实现说明

借鉴 Myntra 的 fail-closed 思路，用 nftables 自己实现，代码与它无关
（Myntra 本体是桌面应用且作者禁止中国大陆使用，不进固件）。

## 解决什么问题

PassWall 正常时境外流量走节点；但节点断开、核心崩溃、规则未覆盖时，
流量会回退直连，境外网站（尤其 Claude）会看到家里真实 IP。
严格模式保证：**受保护网段的境外流量要么走代理，要么丢弃，永不直连。**

## 组成（files/ overlay，编译时打进固件）

| 文件 | 作用 |
|---|---|
| `etc/config/strictmode` | UCI 配置：开关、受保护网段（可多条 CIDR/单 IP，预填 192.168.2.0/24 仅为初始值）、守卫选项 |
| `etc/init.d/strictmode` | procd 守护：周期探测节点健康，状态变化时重装规则 |
| `usr/sbin/strictmode-apply` | 规则生成器：按 healthy/unhealthy 生成 `inet strictmode` nft 表 |
| `www/luci-static/resources/view/strictmode.js` 等 | LuCI 配置页（网络 → 防泄漏严格模式），保存即重启服务生效 |

## 规则逻辑（forward 链，优先级 -10，在 fw4 转发链之前判定丢弃）

1. `ct state established,related accept` — 已建立连接不断。
2. 配置了 `proxy_mark` 时，带 PassWall mark 的流量放行（已走代理）。
3. 目的地址为私有/保留段（含 `direct_net` 自定义段）放行 —
   局域网互访、到路由器本身、国内私有段不受影响。
4. DNS 防绕过（`dns_guard`）：受保护源直连外网 UDP 53 / TCP 53,853 丢弃，
   强制走路由器 DNS 分流（到路由器本身的 DNS 在第 3 步已放行）。
5. 节点断开（unhealthy）：受保护源其余全部流量丢弃 —— fail-closed。
6. 节点健康（healthy）：境外 TCP 交给 PassWall 分流；境外 UDP 若配置了
   mark 则未标记的丢弃（WebRTC/STUN 防泄漏）；IPv6 受保护源在未配置
   mark 时保守丢弃境外 IPv6（无法区分是否走代理时宁可断）。

## 节点健康判定

默认 `health_cmd=auto`：PassWall UCI 启用 **且** xray/sing-box 进程在跑，
视为健康。开机先按 unhealthy 装规则（fail-closed），探测健康后才放开，
避免开机窗口泄漏。检查间隔默认 15 秒（`check_interval` 可调）。
判定不够准时可把 `health_cmd` 改成自定义命令（如探测本地 socks 端口），
退出码 0 视为健康。

已知局限：进程在跑但节点实际不通（服务器宕机、线路断）时 auto 判定仍为
健康，此时 PassWall 自身的故障转移/断流表现决定流量去向；要更严，
用自定义 health_cmd 做真实连通性探测。

## 与 PassWall 的配合

- 不改 PassWall 任何配置，只在 forward 链做兜底丢弃；PassWall 的
  tproxy 规则在 prerouting 阶段已把代理流量劫走，不经过本表的丢弃逻辑
  （被劫走的包目的地址变为路由器本地）。本表拦的是「没被劫走、想直连
  出去」的漏网流量。
- 国内直连名单中的公网 IP：健康时由 PassWall 判定直连放行；节点断开时
  受保护源到国内公网 IP 的新连接也会被丢弃（本表无法区分国内外公网段，
  宁可断不可漏）。这是严格模式的已知代价：节点断开期间受保护网段
  基本只能访问局域网。介意的话关掉严格模式或缩小受保护网段到单台设备。
- `proxy_mark` 需与 PassWall 实际打的 mark 一致才有意义，装机后用
  `nft list ruleset | grep mark` 核对再填；不填则走保守策略。

## 验证方法

```sh
nft list table inet strictmode     # 看当前规则
logread | grep strictmode          # 看状态切换日志
# 手动模拟节点断开：
/usr/sbin/strictmode-apply unhealthy   # 受保护设备应无法访问境外、局域网正常
/usr/sbin/strictmode-apply healthy     # 恢复
```
