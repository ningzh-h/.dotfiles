# Karousel 速查 / 上手教程

Karousel 是 KWin 的滚动平铺脚本：所有窗口排成一条横向的“列带”，每列可以再上下切分。它**不是** Niri 那样的无限循环工作区，也不会自动把屏幕外窗口拉回来。

> 这一页只写日常会用到的操作；完整配置在“系统设置 → 窗口管理 → KWin 脚本 → Karousel → 齿轮”。

## 1. 先记住四个方向键

| 快捷键 | 作用 |
| --- | --- |
| `Meta + A` / `Meta + D` | 焦点移到左 / 右列 |
| `Meta + W` / `Meta + S` | 焦点移到上 / 下窗口（列内切分） |
| `Meta + Shift + A/D/W/S` | 把当前窗口移动到左/右/上/下 |
| `Meta + Home` / `Meta + End` | 焦点跳到最左 / 最右列 |

`Meta` 就是 Super 键。若某个组合被 KDE 自带快捷键占用，去“系统设置 → 快捷键 → Karousel”重绑；Karousel 不强制使用默认键。

## 2. 新窗口为什么很窄？

Karousel 会把新窗口作为**新列**插入，列宽沿用窗口自己的初始宽度。终端通常按 80 列启动，所以在 2560 宽的屏幕上会显得很窄，贴在边上。

处理方式（按顺手程度排序）：

1. `Meta + R`：循环预设列宽（默认 `50% → 100%`），最常用；
2. `Meta + Ctrl + +` / `Meta + Ctrl + -`：小幅增/减列宽；
3. `Meta + Ctrl + X`：把可见列宽平均；
4. `Meta + Alt + Return`：把当前列滚动到屏幕中央。

如果你希望终端**永远浮在平铺层之上**，而不是成为一列，可在 Karousel 的 `windowRules` 里加：

```json
{ "class": "konsole", "tile": false }
```

这不是默认行为；浮窗和“可移动的列”是两种不同手感，先试 `Meta+R` 再决定。

## 3. 列、堆叠、滚动

| 快捷键 | 作用 |
| --- | --- |
| `Meta + X` | 当前列切换堆叠（只显示活动窗口） |
| `Meta + R` / `Meta + Shift + R` | 正向/反向循环预设列宽 |
| `Meta + Ctrl + +` / `Meta + Ctrl + -` | 列宽微调 |
| `Meta + Ctrl + X` | 可见列宽平均 |
| `Meta + Alt + A` / `Meta + Alt + D` | 向左/右滚动一列 |
| `Meta + Alt + PgUp` / `Meta + Alt + PgDn` | 连续滚动 |
| `Meta + Alt + Home` / `Meta + Alt + End` | 滚动到最左/最右 |
| `Meta + Alt + Return` | 当前窗口居中 |
| `Meta + Ctrl + Return` | 把 Karousel 网格移到当前屏幕 |

滚到头会停住，不会循环；这是刻意设计，避免误触后“瞬移”。

## 4. 数字键与多桌面

| 快捷键 | 作用 |
| --- | --- |
| `Meta + 1..9` | 焦点跳到第 N 列 |
| `Meta + Shift + 1..9` | 把当前窗口移到第 N 列 |
| `Meta + Ctrl + Shift + 1..9` | 把当前列移到第 N 个位置 |
| `Meta + Ctrl + Shift + F1..F12` | 把列移到第 N 个虚拟桌面 |
| `Meta + Ctrl + Shift + Alt + F1..F12` | 把当前列及后续列移到第 N 个虚拟桌面 |

带数字/功能键的绑定可能需要按键盘布局微调（例如 `Meta+Shift+1` 在部分布局上要写成 `Meta+!`）。

## 5. 浮动与退出平铺

| 快捷键 | 作用 |
| --- | --- |
| `Meta + Space` | 当前窗口在平铺/浮动间切换 |
| 鼠标拖拽窗口边缘 | 默认会取消平铺；可在 Karousel 设置里关闭 |

## 6. 配置与限制

- 配置：`~/.config/kwinrc` 的 `[Script-karousel]` 组；install.sh 会把四边 `gapsOuter*` 设为 `0`，窗口之间仍保留 `gapsInner*`（默认 8px）。
- 限制：单屏；不支持“显示在所有桌面”；不支持多 activities；每个虚拟桌面各自一套网格。
- 更新/卸载：

```bash
kpackagetool6 --type=KWin/Script --upgrade=/path/to/ricing/kwin/karousel/package
kpackagetool6 --type=KWin/Script --remove=karousel
```

改完包或配置后，注销/重登最稳；只想立即重载可试：

```bash
qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript karousel
qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadDeclarativeScript \
  ~/.local/share/kwin/scripts/karousel/contents/ui/main.qml karousel
```
