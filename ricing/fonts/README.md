# 字体

- UI / 菜单 / 标题栏：`IBM Plex Sans 11`
- 终端：`Hack Nerd Font Mono 12`
- 输入法候选：`Noto Sans CJK SC 13`
- 面板时钟：`IBM Plex Sans 14`，字重 600

`apply-modern-flat.sh` 通过 `kwriteconfig6` 写入 `kdeglobals` 和面板时钟 applet。字体本身需要系统已安装；Ubuntu 上可用 `fc-list | grep -i 'IBM Plex Sans'` 检查。
