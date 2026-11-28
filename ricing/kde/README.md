# KDE 面板 / 玻璃层

当前策略：**单条底部面板**，不加上顶栏。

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

## Kvantum（Qt 应用玻璃）

见 [../kvantum/README.md](../kvantum/README.md)。它只改 Qt 应用背景，不改面板；
面板的半透明来自 `panelOpacity=2` + KWin Blur。

## 还没做

- 顶栏（当前没有，也建议暂不加）
- Panel Colorizer 自定义面板背景（原生 Translucent 已够用时可跳过）
- Klassy 标题栏透明/模糊（会动窗口装饰，且有全屏 direct scanout 风险）
