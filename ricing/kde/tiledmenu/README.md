# Tiled Menu（Windows 10 大磁贴）

来源：<https://github.com/nirwin81/plasma-applet-tiledmenu-prime>
版本：1.3.0，upstream commit `c0cf494`。
许可：GPL-2.0-or-later（`LICENSE`；`package/metadata.json` 原始声明）。

这是 Plasma 6 的弹窗式启动器，元数据声明
`X-Plasma-Provides: org.kde.plasma.launchermenu`，因此替换掉 Kickoff 后
`Meta` 会直接打开它，不需要额外改快捷键。

## 安装

```sh
kpackagetool6 --type Plasma/Applet --install ricing/kde/tiledmenu/package
# 已安装时：
kpackagetool6 --type Plasma/Applet --upgrade ricing/kde/tiledmenu/package
```

安装后右键底栏 → 进入编辑模式 → 添加“Tiled Menu”，并删除原来的 Kickoff
（或者把 Tiled Menu 放在最左）。`Meta` 的 `activate application launcher`
保持默认即可。

直接改 applet 的 `plugin=` 更快，但必须先备份 `plasma-org.kde.plasma.desktop-appletsrc`，并删掉旧 Kickoff 的 `[Configuration]`。改完若 Plasmashell 退出，用 `systemctl --user restart plasma-plasmashell.service`；不要用 `plasmashell --replace` 反复硬重启。

本机当前配置：`tileModel` 为本目录 `tile-layout.json` 的 Base64 JSON；
`defaultAppListView=TilesOnly`、`sidebarFollowsTheme=false`、
`sidebarBackgroundColor=#B0303446`、`defaultTileTransparent=true`、
`tileCornerRadius=8`。这些在“配置 Tiled Menu”里也能改，参考快照见 `settings.conf`。

**注意**：`TilesOnly` 会隐藏搜索输入框（`SearchView.showTilesOnly` 设置 `config.showSearch=false`）；点侧栏搜索按钮才会出现。`tileModel` 为空时会显示 “Getting Started” 教程，不是坏了。

## 主题说明

Tiled Menu 是 Plasma QML 插件，不走 Kvantum；背景/侧栏跟随 Plasma 颜色主题，
tile 默认颜色由 Plasma 的 `theme.buttonBackgroundColor` 决定。想要更“cheatsheet”
的半透明效果，可以继续调 `sidebarBackgroundColor` 的 alpha（`#AARRGGBB`），
或给它加 KWin 窗口规则；不要期待它和 Konsole 的 KWin blur 完全一致。

## 常见坑

- TiledScreen 包不完整（缺 `Components/Tile/Grid.qml`）已卸载；不要和 Tiled Menu 混装。
- 替换 Kickoff 后 Plasmashell 可能退出；用 systemd 用户服务恢复，见上。
- 背景是 QML alpha，不是 KWin blur；想调透明度改 `sidebarBackgroundColor` 的 `#AARRGGBB`。
- QML 日志里的 `TileGrid.qml ScrollBar anchor` / `AppletConfig themeName` 是非致命警告，不影响使用。
- 安装器只装插件包，不会覆盖你当前 applet 的 `tileModel`；换机器要重新填或导入布局。

更多见 [`../../TROUBLESHOOTING.md`](../../TROUBLESHOOTING.md)。

## 许可

- 插件代码：GPL-2.0-or-later，见 `LICENSE`。
- 布局文件 `tile-layout.json` 只是桌面条目引用，可自由修改。
