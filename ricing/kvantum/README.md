# Kvantum — Catppuccin Frappé (Blue)

只做 Qt 应用的半透明背景，不改变 Plasma 面板；面板由 `plasmashellrc` 的
`panelOpacity=2` + KWin Blur 负责。

## 依赖

`qt-style-kvantum`（Qt 5/6 style engine）由用户手动安装：

```bash
sudo apt install qt-style-kvantum qt-style-kvantum-themes
```

## 安装

装好引擎后，`install.sh` 会自动复制主题并写入 `widgetStyle=kvantum`；也可以手动：

```bash
mkdir -p ~/.config/Kvantum
cp -a ricing/kvantum/catppuccin-frappe-blue ~/.config/Kvantum/
# 写入主题名
kwriteconfig6 --file ~/.config/Kvantum/kvantum.kvconfig --group General --key theme catppuccin-frappe-blue
# 让 KDE 使用 Kvantum 作为 Qt style
kwriteconfig6 --file ~/.config/kdeglobals --group General --key widgetStyle kvantum
```

注销/重登后生效；先在 Kvantum Manager 里预览，避免直接改全局 style 后不喜欢。

当前主题关键值：

```ini
translucent_windows=true
blurring=true
reduce_window_opacity=45
transparent_dolphin_view=true
```

- `reduce_window_opacity=45` 比 18 明显；太透可降回 20–25。
- Dolphin 只开 `translucent_windows` 仍可能实心，必须 `transparent_dolphin_view=true`。
- 只对 Qt 应用生效；**Plasma 面板、Tiled Menu、GTK/Electron 不走它**。
- 已有窗口不会变；`kvantummanager --set` 后重开应用，必要时注销。
- 撤销：`kdeglobals widgetStyle` 改回 `Breeze`，或删 `~/.config/Kvantum/catppuccin-frappe-blue`。
需要撤销：把 `widgetStyle` 改回 Breeze，或删除 `~/.config/Kvantum/catppuccin-frappe-blue`。

上游：https://github.com/catppuccin/kvantum ，MIT。
