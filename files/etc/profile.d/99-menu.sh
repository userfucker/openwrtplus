# 本地控制台登录自动显示菜单；SSH 登录不弹
case "$(tty 2>/dev/null)" in
	/dev/tty1|/dev/console)
		[ -x /usr/bin/menu ] && /usr/bin/menu
		;;
esac
