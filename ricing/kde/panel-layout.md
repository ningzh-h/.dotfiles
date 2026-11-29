# 底栏 + 右侧系统栏

当前 Plasma 6 布局（2026-11-29）：

## 底栏（Panel 2）

只保留：

- `com.github.nirwin81.tiledmenuprime`（Tiled Menu 按钮）
- `org.kde.plasma.quicklaunch`（固定应用，不是运行任务列表）

固定应用：Konsole、Zed、Zen、Dolphin、Kate、Neovim。

面板属性：

- `height=54`、`panelLengthMode=1`（Fit content）、`alignment=132`（居中）
- `floating=true`、`panelVisibility=1`（Auto Hide）、`panelOpacity=2`（Translucent）
- 不再有 Pager、Task Manager、Show Desktop、System Tray、Digital Clock

应用切换用 `Alt+Tab` 或 `Meta` 打开 Tiled Menu；运行中的窗口不会出现在底栏。

## 右侧系统栏（Panel 27）

- 位置：右侧，`height=48`（厚度）、`length=600`、`lengthMode=custom`、`alignment=center`
- 内容：`org.kde.plasma.digitalclock`、`org.kde.plasma.systemtray`
- `floating=true`、`hiding=autohide`、`opacity=translucent`
- 鼠标碰右边缘滑出；没有快捷键。KDE 面板没有原生“全局快捷键呼出”，要纯键盘需要额外 KWin script，暂不做。

## 常见坑

- Quicklaunch 普通模式拖不动图标：右键底栏 → **Enter Edit Mode**，或右键 Quicklaunch → “编辑启动器”后再拖。
- `launcherUrls` 必须是 `file:///...desktop`；`applications:...` 会显示通用文档图标。
- 运行中的窗口不显示，因为这里是 Quicklaunch，不是 Task Manager；应用切换用 `Alt+Tab` 或 `Meta`。
- 右侧栏 `height=48` 是厚度，`length=600` 是长度；`panelLengthMode` 用 `2`（Custom）。
- 改面板后若布局异常，先 `systemctl --user restart plasma-plasmashell.service`；不要用 `plasmashell --replace` 反复硬重启。
- applet/panel id 是本机生成的，换机器要按上面 GUI 步骤重建，不要复制 id。

## 复现提示

这些 applet id、panel id 是本机 Plasma 生成的，不要直接复制到另一台机器。更稳的做法是在 Plasma 里手动：

1. 编辑底栏：删除 Pager/任务管理器/Show Desktop/系统托盘/数字时钟；添加 Quicklaunch，拖入固定应用。
2. 新建右侧面板：添加数字时钟 + 系统托盘，设为自动隐藏、长度 600、厚度 48。
3. 底栏设为 Fit content、居中、Auto Hide、Translucent。

如果自动脚本重跑 `install.sh`，它只会写底栏 Dock 的 view 属性，不会重建 Quicklaunch/右侧面板；需要按上面手动补。
