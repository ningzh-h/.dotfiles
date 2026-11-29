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
reduce_window_opacity=0
transparent_dolphin_view=true
```

- `reduce_window_opacity=0` 表示 Kvantum 不额外降低窗口不透明度；Dolphin 的实际透明由 KWin rule 控制，避免两层叠加。
- Dolphin 只开 `translucent_windows` 仍可能实心，必须 `transparent_dolphin_view=true`。
- 只对 Qt 应用生效；**Plasma 面板、Tiled Menu、GTK/Electron 不走它**。
- 已有窗口不会变；`kvantummanager --set` 后重开应用，必要时注销。
- 撤销：`kdeglobals widgetStyle` 改回 `Breeze`，或删 `~/.config/Kvantum/catppuccin-frappe-blue`。
需要撤销：把 `widgetStyle` 改回 Breeze，或删除 `~/.config/Kvantum/catppuccin-frappe-blue`。

上游：https://github.com/catppuccin/kvantum ，MIT。

## Dolphin 整窗透明（重要）

本机是 KDE Wayland + 150% 缩放。Kvantum 1.1.5 在 Qt6/Wayland 下即使设置
`translucent_windows=true`、`reduce_window_opacity=0`、`noninteger_translucency=true`，
Dolphin/Kate 的整窗仍可能看起来实心；这是 Kvantum 只给窗口背景加 alpha、而 Qt6 窗口表面未走 ARGB 的限制。

真正让 Dolphin 整窗透出壁纸的是 **KWin Window Rule**：

- `ricing/kde/kwin-dolphin-opacity.conf`
- `opacityactive/opacityinactive=80`（80% 不透明 = 20% 透明），`*rule=2`（Force），`wmclassmatch=2`（substring，匹配 dolphin）
- 应用到 `~/.config/kwinrulesrc` 后 `qdbus6 org.kde.KWin /KWin reconfigure`，重开 Dolphin。

这个方案是整窗透明度，不是真模糊；标准 KWin blur 不会自动给强制透明的窗口加模糊。要毛玻璃需要另装 Force Blur 类 KWin effect。

改数值：`DOLPHIN_OPACITY=30 ./ricing/kde/apply-dolphin-opacity.sh`（30 = 30% 不透明 = 70% 透明；当前默认 80）。
