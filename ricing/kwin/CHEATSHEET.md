# Karousel 速查 / 日常使用

Karousel 是 KWin 的滚动平铺脚本：所有窗口排成一条横向的“列带”，每列可以再上下切分。它**不会自动循环**，滚到头会停住；也没有“当前是第几列”的提示条，所以这套配置**不再绑定数字跳列**。

> `Meta` 就是 Super / Windows 键。旧的数字跳列、预设宽度循环、堆叠、挤列、居中、屏幕切换都已移除；列宽只保留小幅加宽/变窄。
>
> 安装/重置：
>
> ```bash
> ./ricing/kwin/karousel-shortcuts.sh
> ```

## 基础操作

| 快捷键 | 作用 |
| --- | --- |
| `Meta + Ctrl + H` / `L` | 焦点移到左 / 右列 |
| `Meta + Ctrl + K` / `J` | 焦点移到上 / 下窗口（列内切分） |
| `Meta + Shift + H` / `L` | 把当前窗口向左 / 右移动 |
| `Meta + Shift + K` / `J` | 把当前窗口向上 / 下移动 |
| `Meta + Alt + H` / `L` | 把当前整列向左 / 右移动 |
| `Meta + Alt + ,` / `.` | 焦点跳到最左 / 最右列 |
| `Meta + Alt + A` / `D` | 向左 / 右滚动一列 |
| `Meta + Alt + =` / `-` | 当前列加宽 / 变窄 |
| `Meta + Space` | 当前窗口在平铺 / 浮动之间切换 |

方向键和 `Home/End` 没有使用：不少笔记本的 `Home/End` 在小键盘上，需要关 NumLock。

## 为什么没有数字跳列

Karousel 的列没有标题栏或编号提示，日常使用时很难知道“当前是第 3 列还是第 4 列”。如果你能接受“眼睛数一下”，可以在 Karousel 设置里自行绑定 `Alt+1..9`（焦点）和 `Alt+Shift+1..9`（移动窗口）；默认配置故意不加这 18 个快捷键，避免和 KDE/Zen/应用快捷键抢。

## 新窗口为什么很窄

Karousel 把新窗口作为**新列**插入，列宽沿用窗口自己的初始宽度；终端通常按 80 列启动，所以在 2560 宽的屏幕上会显得窄。这是 Karousel 的列模型，不是 bug。

当前只保留 `Meta+Alt+=` / `-` 的小幅加宽/变窄；不再提供预设宽度循环、最大/最小宽度。需要更大范围时：

1. 用鼠标拖窗口边界；
2. 在 Konsole profile 里改默认列数；
3. 如果以后想恢复预设循环，再在 Karousel 设置里绑定 `Cycle through preset column widths`。

四边空档由 `[Script-karousel] gapsOuterTop/Bottom/Left/Right=0` 控制，已经设为 0；窗口之间仍有 8px 的 `gapsInner*`。

## 浮动与退出平铺

`Meta+Space` 是**浮动当前窗口**，不是“关闭整个平铺”。浮动后窗口保留当前几何，看起来可能偏扁或偏宽；再按一次回到平铺。若不想要这个行为，可在「系统设置 → 快捷键 → Karousel」里解绑 `Toggle floating`。

## 关于 Meta+Alt+L

KDE 的键盘布局切换器默认占用 `Meta+Alt+L`。这台机器只配置了 `us` 一个布局，所以该快捷键没有实际用途；`karousel-shortcuts.sh` 会备份 `kglobalshortcutsrc` 后把它解绑，把 L 让给“移动列”。如果以后加了第二个键盘布局，去「系统设置 → 快捷键 → 键盘布局切换器」重新绑定即可；备份文件是 `~/.config/kglobalshortcutsrc.bak-<时间>`。

## 配置与限制

- 配置：`~/.config/kwinrc` 的 `[Script-karousel]` 组；四边 `gapsOuter*` 已设为 0。
- 快捷键：`karousel-shortcuts.sh` 写入 `~/.config/kglobalshortcutsrc` 并调用 KGlobalAccel 立即生效；幂等，重复运行不会重复改。
- `Meta+Ctrl+Return` 的“把网格移到当前屏幕”只对多显示器有意义；这台只有一块 `eDP-1`，所以已移除，不生效是正常的。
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
