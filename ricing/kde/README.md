# KDE 面板 / 玻璃层

当前策略：**单条底部 Dock + 右侧自动隐藏系统栏**，不加上顶栏。

## 面板 Dock 化（已应用）

`~/.config/plasmashellrc` 的 `[PlasmaViews][Panel 2]`：

| 键 | 值 | 含义 |
| --- | --- | --- |
| `floating` | `1` | 悬浮面板（与屏幕边缘留缝） |
| `panelVisibility` | `1` | Auto Hide，鼠标碰到底边才出现 |
| `panelOpacity` | `2` | Translucent（配合 KWin Blur） |
| `panelLengthMode` | `1` | Fit content，居中短条 |
| `alignment` | `132` | 居中 |
| `offset` | `0` | 不从默认位置偏移 |
| `[Defaults] thickness` | `54` | 面板厚度；想更薄可改 48 |

`install.sh` 会调用 [apply-panel-dock.py](apply-panel-dock.py) 合并这些键；`--no-panel` 可跳过。参考快照见 [panel-dock.conf](panel-dock.conf)。恢复：用安装前备份
`~/.dotfiles-backup-20261129-010448/plasmashellrc` 覆盖，或把
`panelVisibility` 改回 `0`、`floating` 改回 `0`。

## 可收缩的取舍

- **Auto Hide（当前）**：最沉浸，但时钟/任务全部消失，鼠标碰边才出现。
- **Dodge Windows**：`panelVisibility=2`，只有窗口贴到底边时才隐藏，日常仍看得到时钟。
- **Always Visible**：`panelVisibility=0`，不收缩。

如果 Auto Hide 让你觉得“看不到时间/任务”，优先切 Dodge Windows；仍然不满足再考虑顶栏。

## 面板 / 启动器踩坑

- 底栏现在是 **Quicklaunch（固定应用）**，不是 Task Manager；运行中的窗口不会出现在底栏，这是设计选择。
- Quicklaunch 图标要排序，必须右键底栏 → **Enter Edit Mode**，或右键 → “编辑启动器”；普通模式拖不动。
- `launcherUrls` 用 `file:///...desktop`；`applications:` 前缀会变成通用文档图标。
- Tiled Menu 替换 Kickoff 后若 Plasmashell 退出，用 `systemctl --user restart plasma-plasmashell.service`；不要反复 `plasmashell --replace`。
- 右侧 Panel 27 的 `height` 是厚度，`length` 是长度；`panelLengthMode=2` 才是固定长度。
- 本机 applet/panel id 不要复制到另一台机器；复现按 [panel-layout.md](panel-layout.md)。

完整问题与解决：[`../TROUBLESHOOTING.md`](../TROUBLESHOOTING.md)。

## Kvantum（Qt 应用玻璃）

见 [../kvantum/README.md](../kvantum/README.md)。它只改 Qt 应用背景，不改面板；
面板的半透明来自 `panelOpacity=2` + KWin Blur。Tiled Menu 是 Plasma QML，也不走 Kvantum。

## 还没做

- 顶栏（当前没有，也建议暂不加）
- Panel Colorizer 自定义面板背景（原生 Translucent 已够用时可跳过）
- Klassy 标题栏透明/模糊（会动窗口装饰，且有全屏 direct scanout 风险）

## Dolphin 整窗透明

Kvantum 在 Qt6/Wayland 下无法让 Dolphin 整窗透出壁纸；使用 `kwin-dolphin-opacity.conf`（KWin Window Rule，`opacityactive=80`，即 80% 不透明）作为实际方案。安装后 `qdbus6 org.kde.KWin /KWin reconfigure`，重开 Dolphin。

改不透明度只改一处：`DOLPHIN_OPACITY=30 ./ricing/kde/apply-dolphin-opacity.sh`（KWin 用不透明度，30 = 70% 透明；当前默认 80）。
