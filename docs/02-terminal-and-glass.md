# 玻璃不是一种颜色：终端、Dock 与 KDE 视觉层

## “透明”出现的第一个误会

Ricing 里最容易被混为一谈的三个词是：

- **配色**：背景是深蓝还是深灰；
- **透明度**：窗口是否让后面的内容透出来；
- **模糊**：透出来的内容是清晰还是被磨砂。

它们分别由不同层控制：

```text
配色        -> 应用/主题自己的颜色表
整窗透明    -> 合成器或应用自己的窗口属性
背景模糊    -> 合成器的 blur effect
背景图      -> 应用自己的背景绘制
```

所以“我换了 Catppuccin，为什么没有毛玻璃”是一个层错位的问题。**配色不提供材质。**

## 终端：Konsole 能把背景图做得很好，但条件很具体

Konsole 的背景图支持藏在一个不显眼的地方：**颜色方案（color scheme）**，不是 profile。

一个可用的终端颜色方案包含：

```ini
[General]
Description=Catppuccin Frappé (terminal)
Opacity=0.85
Blur=true
Wallpaper=/absolute/path/to/terminal-background.webp
FillStyle=Stretch
WallpaperOpacity=0.55
WallpaperFlipType=NoFlip
```

这里有三个实际踩过的点：

1. **`Wallpaper` 必须是绝对路径，不能写 `file://`**
   - 写 `file:///...` 时，配置能读，但图不显示；
   - 改成 `$HOME/.../background.webp` 这类绝对路径才生效。

2. **`Opacity` 是整窗透明度，`WallpaperOpacity` 是背景图自身的不透明度**
   - 前者让窗口透出后面的桌面；
   - 后者控制“图有多显眼”。
   - 两个都调，才能既看到图，又不影响读字。

3. **KWin 的模糊只对真正参与合成的窗口生效**
   - 终端窗口自己的半透明背景可以被模糊；
   - 但一张不透明的背景图，不会被“模糊”成玻璃。

最终的选择是：桌面用一张深蓝星空图，终端内部单独用一张灰色底的角色插画。终端图只放在本地，不提交到公开仓库——**个人壁纸不属于配置代码。**

Yakuake 复用同一个 Konsole profile，所以它不需要另一套颜色；只需要：

```ini
[Desktop Entry]
DefaultProfile=<profile-name>.profile
```

以及一个自启项。**下拉终端和普通终端共享材质，但不共享窗口生命周期。**

## Kvantum：Qt 应用的透明，不是一个开关

Kvantum 看起来像“Qt 全局主题”，但它对“整窗透明”的支持受很多条件影响：

- `translucent_windows=true`；
- `blurring=true`；
- `reduce_window_opacity=...`；
- `noninteger_translucency`；
- 合成器、缩放比例、Qt 版本、Wayland。

在 150% 缩放 + Qt6 + Wayland 的环境里，把 `reduce_window_opacity` 从 30 调到 45、60，**Dolphin 和 Kate 仍然是实心**。这不是主题文件写错，而是这条链路在这个组合下没有把整窗透明度交给合成器。

### 最后的做法：KWin Window Rule

与其继续和 Kvantum 较劲，不如让窗口管理器直接改窗口属性：

```ini
[General]
count=1

[1]
Description=Dolphin translucency
opacityactive=80
opacityactiverule=2
opacityinactive=80
opacityinactiverule=2
types=1
wmclass=dolphin
wmclassmatch=2
```

两个容易漏的字段：

- `opacityactiverule=2`：启用“活动窗口透明度”规则；
- `wmclassmatch=2`：按窗口类精确匹配。

然后：

```bash
qdbus6 org.kde.KWin /KWin reconfigure
```

重开 Dolphin，背景就透出来了。

但必须接受一个事实：

> **KWin 的强制 opacity 只是“半透明”，不是“毛玻璃”。**
> 标准 blur effect 不会因为窗口被强制透明就自动加模糊。

如果要真正的玻璃，需要额外的 blur 效果插件（例如 Force Blur 一类），它有自己的兼容性和性能代价。这一轮没有继续加，因为**半透明已经达到“轻量玻璃”的视觉目标，而模糊不是必须项。**

## Dock、右侧栏与“不要顶栏”

底栏最终只保留两类东西：

- 一个 Tiled Menu 启动器；
- 一组固定应用（Quicklaunch）。

任务栏、分页器、系统托盘、时钟全部移走。理由不是“极简好看”，而是：

- 平铺工作流里，任务栏的窗口列表和 Karousel 的列模型是重复信息；
- 窗口切换用快捷键更快；
- 底部只留“启动”和“固定入口”，视觉噪声最低。

时钟和系统托盘放到右侧自动隐藏的竖栏：

- 鼠标碰到右边缘才出现；
- 不占常驻空间；
- 不需要额外的顶栏。

**顶栏不是必需品。** 在单屏 16:10 的笔记本上，顶栏只会重复底栏和窗口标题的信息。把状态放到右侧边缘，是更经济的做法。

### Tiled Menu：弹窗式磁贴

启动器换成了 Tiled Menu Prime，一个 Plasma QML 插件：

- 弹窗式，不是全屏；
- 支持 Windows 10 风格的大磁贴；
- 背景可以设成半透明；
- 不走 Kvantum，走 Plasma 自己的主题与 QML 绘制。

当前背景：

```ini
sidebarFollowsTheme=false
sidebarBackgroundColor=#B0303446
defaultTileTransparent=true
tileCornerRadius=8
```

`#B0303446` 是带 alpha 的 Catppuccin 底色。它能让后面内容透出来，但**不是 KWin blur**；QML 弹窗的“玻璃感”来自自己的 alpha，而不是合成器。

## Karousel：滚动式平铺的取舍

Karousel 是一个 KWin 脚本，提供类似 Niri 的横向滚动平铺：

- 新窗口成为新列；
- `Meta+Ctrl+h/j/k/l` 在窗口间移动焦点；
- `Meta+Shift+h/j/k/l` 移动窗口；
- `Meta+Alt+h/l` 移动列；
- `Meta+Alt+,/.` 跳到首/末列；
- `Meta+Alt+=/-` 调列宽；
- `Meta+Space` 切换浮动。

它有两个必须接受的限制：

1. **只支持单屏**；
2. **滚动到边缘不会循环**，到最左/最右就停住。

单人单屏、16:10 的笔记本上，这两个限制可以接受；如果是多屏或超宽屏，需要重新评估。

## 这一层的结论

- 先问“这个效果在哪一层”，再问“用什么主题”；
- 配色、透明、模糊、背景图是四件事；
- Konsole 的背景图在颜色方案里，路径必须是绝对路径；
- Kvantum 的整窗透明在 Wayland/Qt6 下不保证；
- KWin Window Rule 能可靠地做整窗半透明，但不会带来模糊；
- 底栏只留启动与固定应用，状态放右侧隐藏栏，是更安静的布局；
- QML 弹窗的玻璃感来自自己的 alpha，不要指望 Kvantum 或 KWin 自动接管。

下一篇会把视线移到“系统外壳”：Shell、输入法、浏览器、图标、光标、字体、锁屏和登录界面。
