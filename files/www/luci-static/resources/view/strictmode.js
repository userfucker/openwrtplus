'use strict';
'require view';
'require form';
'require uci';

return view.extend({
	load: function() {
		return uci.load('strictmode');
	},

	render: function() {
		var m, s, o;

		m = new form.Map('strictmode', _('Claude防泄漏模式'),
			_('PassWall 节点断开时，受保护网段的境外流量直接丢弃，不回退直连泄漏真实 IP；国内直连和局域网互访不受影响。原理见仓库 docs/strictmode.md。'));

		s = m.section(form.NamedSection, 'main', 'strictmode', _('设置'));
		s.addremove = false;

		o = s.option(form.Flag, 'enabled', _('启用Claude防泄漏模式'));
		o.default = o.enabled;
		o.rmempty = false;

		o = s.option(form.DynamicList, 'protected_net', _('受保护网段（IPv4）'),
			_('可增删多条 CIDR 或单 IP，如 192.168.2.0/24、192.168.2.100/32。预填值只是初始示例，改成你自己的局域网段。'));
		o.datatype = 'or(cidr4,ip4addr)';
		o.placeholder = '192.168.2.0/24';

		o = s.option(form.DynamicList, 'protected_net6', _('受保护网段（IPv6）'),
			_('可空。填了才对这些源做 IPv6 防泄漏。'));
		o.datatype = 'or(cidr6,ip6addr)';

		o = s.option(form.DynamicList, 'direct_net', _('额外允许直连的目的网段'),
			_('私有/保留地址默认已放行，这里填额外的，如运营商 IPTV 段。'));
		o.datatype = 'cidr4';

		o = s.option(form.Flag, 'dns_guard', _('DNS 防绕过'),
			_('拦截受保护网段直连外网 53/853，强制走路由器 DNS 分流。'));
		o.default = o.enabled;

		o = s.option(form.Flag, 'ipv6_guard', _('IPv6 防泄漏'));
		o.default = o.enabled;

		o = s.option(form.ListValue, 'udp_policy', _('境外 UDP 策略'));
		o.value('drop_unmarked', _('未走代理的境外 UDP 丢弃（需配置 fwmark）'));
		o.value('off', _('不处理'));
		o.default = 'drop_unmarked';

		o = s.option(form.Value, 'proxy_mark', _('PassWall fwmark'),
			_('PassWall 给已代理流量打的 mark（十六进制，如 0x1）。留空表示不按 mark 放行，UDP/IPv6 守卫更保守。'));
		o.placeholder = '0x1';
		o.rmempty = true;

		o = s.option(form.Value, 'check_interval', _('节点健康检查间隔（秒）'));
		o.datatype = 'range(5,300)';
		o.default = '15';

		o = s.option(form.Value, 'health_cmd', _('健康检查命令'),
			_('auto = 自动探测 PassWall 启用状态与核心进程；或填自定义命令，退出码 0 视为健康。'));
		o.default = 'auto';

		return m.render();
	}
});
