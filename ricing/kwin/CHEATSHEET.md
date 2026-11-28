# Karousel 速查 / 上手教程

Karousel 是 KWin 的滚动平铺脚本：所有窗口排成一条横向的“列带”，每列可以再上下切分。它**不是** Niri 那样的无限循环工作区，也不会自动把屏幕外窗口拉回来。

> 这一页的键位是**避开 KDE 默认快捷键后**的版本（KDE 仍占用 `Meta+A/D/W/S`、`Meta+数字`、`Meta+R`、`Meta+Home/End` 等）。`Meta` 就是 Super / Windows 键。
>
> `install.sh` 会在安装 Karousel 后调用 `karousel-shortcuts.sh` 应用下表；如果以后 KDE 重置了快捷键，重新运行：
>
> ```bash
> ./ricing/kwin/karousel-shortcuts.sh
> ```

## 1. 焦点与窗口移动

| 快捷键 | 作用 |
| --- | --- |
| `Meta + Ctrl + H` / `L` | 焦点移到左 / 右列 |
| `Meta + Ctrl + K` / `J` | 焦点移到上 / 下窗口（列内切分） |
| `Meta + Shift + H` / `L` | 把当前窗口向左 / 右移动 |
| `Meta + Shift + K` / `J` | 把当前窗口向上 / 下移动 |
| `Meta + Alt + Shift + H` / `L` | 把当前整列向左 / 右移动 |
| `Meta + Alt + ,` / `.` | 焦点跳到最左 / 最右列 |
| `Meta + Alt + 1..9` | 焦点跳到第 N 列 |
| `Meta + Alt + Shift + 1..9` | 把当前列移到第 N 个位置 |

方向键和 `Home/End` 没有使用：不少笔记本的 `Home/End` 在小键盘上，需要关 NumLock；方向键也容易被其它全局快捷键占用。

## 2. 新窗口为什么很窄？

Karousel 会把新窗口作为**新列**插入，列宽沿用窗口自己的初始宽度。终端通常按 80 列启动，所以在 2560 宽的屏幕上会显得很窄，贴在边上。

处理方式（按顺手程度排序）：

1. `Meta + Alt + Shift + R`：循环预设列宽（默认 `50% → 100%`），最常用；
2. `Meta + Ctrl + +` / `Meta + Ctrl + -`：小幅增 / 减列宽；
3. `Meta + Alt + M` / `Meta + Alt + Shift + M`：当前列最大 / 最小宽度；
4. `Meta + Alt + Return`：把当前列滚动到屏幕中央。

如果希望终端**永远浮在平铺层之上**，而不是成为一列，可在 Karousel 的 `windowRules` 里加：

```json
{ "class": "konsole", "tile": false }
```

这不是默认行为；浮窗和“可移动的列”是两种不同手感，先试 `Meta+Alt+Shift+R` 再决定。

## 3. 列、堆叠、滚动

| 快捷键 | 作用 |
| --- | --- |
| `Meta + Alt + X` | 当前列切换堆叠（只显示活动窗口） |
| `Meta + Alt + Shift + R` / `E` | 正向 / 反向循环预设列宽 |
| `Meta + Ctrl + +` / `Meta + Ctrl + -` | 列宽微调 |
| `Meta + Alt + Q` / `E` | 把左 / 右相邻列挤进屏幕 |
| `Meta + Alt + A` / `D` | 向左 / 右滚动一列 |
| `Meta + Alt + PgUp` / `PgDn` | 连续滚动 |
| `Meta + Alt + Shift + A` / `D` | 滚动到最左 / 最右 |
| `Meta + Alt + Return` | 当前窗口居中 |
| `Meta + Ctrl + Return` | 把 Karousel 网格移到当前屏幕 |

滚到头会停住，不会循环；这是刻意设计，避免误触后“瞬移”。

## 4. 数字键与多桌面

| 快捷键 | 作用 |
| --- | --- |
| `Meta + Alt + 1..9` | 焦点跳到第 N 列 |
| `Meta + Alt + Shift + 1..9` | 把当前列移到第 N 个位置 |

KDE 自己占用了 `Meta+1..9`（任务栏应用），所以这里统一加了 `Alt`。多桌面的“把列移到第 N 个虚拟桌面”仍使用 Karousel 的 `F1..F12` 默认组合，和 KDE 有冲突；需要时到「系统设置 → 快捷键 → Karousel」单独绑，不建议日常使用。

## 5. 浮动与退出平铺

| 快捷键 | 作用 |
| --- | --- |
| `Meta + Space` | 当前窗口在平铺 / 浮动之间切换 |

注意：`Meta+Space` 是**浮动当前窗口**，不是“关闭整个平铺”。浮动后窗口保留当前几何，可能看起来扁或宽；再按一次可以回到平铺。若想要它恢复合适比例，浮动前先用 `Meta+Alt+Shift+R` 调列宽，或浮动后手动拖拽。

鼠标拖拽窗口边缘默认会取消平铺；可在 Karousel 设置里关闭。

## 6. 配置与限制

- 配置：`~/.config/kwinrc` 的 `[Script-karousel]` 组；install.sh 会把四边 `gapsOuter*` 设为 `0`，窗口之间仍保留 `gapsInner*`（默认 8px）。
- 快捷键：`karousel-shortcuts.sh` 会写入 `~/.config/kglobalshortcutsrc`，并调用 KGlobalAccel 立即生效；脚本是幂等的，重复运行不会重复改。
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
