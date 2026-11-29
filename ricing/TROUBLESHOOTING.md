# Ricing 踩坑记录

记录 2026-11-28 / 29 这一轮 KDE ricing 实际遇到的问题、原因和最终处理。
目标不是“列所有可能”，而是下次改配置时不用重新猜。改完记得先看 [README](README.md) 的资产表，再回来查这里。

## 当前关键值

| 项目 | 当前值 | 文件 |
| --- | --- | --- |
| Konsole 透明 | `Opacity=0.75`、`Blur=true` | `ricing/konsole/catppuccin-frappe-transparent.colorscheme` |
| Konsole 配置 | `ning.profile`，`LineSpacing=0`、`TerminalMargin=0` | `ricing/konsole/ning.profile` |
| Kvantum | `translucent_windows=true`、`blurring=true`、`reduce_window_opacity=0`、`transparent_dolphin_view=true` | `ricing/kvantum/catppuccin-frappe-blue/` |
| 底栏 Panel 2 | 54px，Fit content、居中、Auto Hide、Translucent，仅 Tiled Menu + Quicklaunch | `ricing/kde/panel-dock.conf` |
| 右侧 Panel 27 | 48px，右侧，Auto Hide，时钟 + 托盘 | `ricing/kde/panel-right.conf` |
| Tiled Menu | 11 个磁贴，`sidebarBackgroundColor=#B0303446`，透明 tile | `ricing/kde/tiledmenu/settings.conf`、`tile-layout.json` |
| Karousel | 四边 gap 0，内部 8；只保留焦点/移动/列/滚动/列宽/浮动 | `ricing/kwin/README.md`、`karousel-shortcuts.sh` |

> 改仓库里的文件，不要改安装后的目标；`~/.config/nvim`、`~/.vimrc`、`~/.config/starship.toml` 是符号链接，其余是 `install.sh` 复制过去的。

## 1. 玻璃 / 透明

### 1.1 Konsole 看起来还是实心

**现象**：`Opacity=0.85`、`Blur=true` 写了，窗口还是纯色。
**原因 / 排查**：

1. `ning.profile` 的 `ColorScheme` 必须等于 colorscheme 文件名去掉 `.colorscheme` 的后缀，也就是 `catppuccin-frappe-transparent`，不是 `Description` 里的显示名。
2. `[General]` 里同时要 `Blur=true` 和 `Opacity<1`；只改 profile 的 `Opacity` 不够，透明属于 color scheme。
3. `LineSpacing`、`TerminalMargin` 不为 0 会在底部留空白，看起来像“透明了但下面多一条”。当前都设 0。
4. **已打开的 Konsole 不会自动换**；新开窗口或重启 Yakuake 才生效。
5. 现在用 `0.75`（不是 0.85）让透明更明显；太透影响读代码就改回 0.85。

**验证**：

```bash
kreadconfig6 --file ~/.local/share/konsole/catppuccin-frappe-transparent.colorscheme \
  --group General --key Opacity
kreadconfig6 --file ~/.local/share/konsole/ning.profile \
  --group Appearance --key ColorScheme
```

### 1.2 Dolphin / Qt 应用还是实心

**现象**：Dolphin 背景纯色，Kvantum 看起来没生效。
**原因**：Kvantum 只改 Qt 应用；需要引擎、主题、`widgetStyle` 三者同时成立，且**注销重登**后新进程才换；已有窗口不会变。
**解决**：

```bash
kwriteconfig6 --file ~/.config/Kvantum/kvantum.kvconfig --group General --key theme catppuccin-frappe-blue
kwriteconfig6 --file ~/.config/kdeglobals --group General --key widgetStyle kvantum
kvantummanager --set catppuccin-frappe-blue
```

检查主题里：

```ini
translucent_windows=true
blurring=true
reduce_window_opacity=0
transparent_dolphin_view=true
```

- `reduce_window_opacity` 是“降低不透明度”的百分比，不是 alpha；30 比 18 明显。
- Dolphin 还要 `transparent_dolphin_view=true`，只开 `translucent_windows` 时它的 view 仍可能实心。
- **注销重登**；`kvantummanager --set` 只对之后启动的进程生效。
- KWin 的 blur effect 必须开着；面板/Tiled Menu 能半透明说明合成器没问题。
- GTK/Electron（Zen、腾讯文档等）**不走 Kvantum**，不要期待它们变玻璃。
- Tiled Menu 是 Plasma QML，也不走 Kvantum；它的透明来自自己的 `sidebarBackgroundColor`。

### 1.3 面板 / Tiled Menu 的透明

- 底栏和右栏：`panelOpacity=2`（Translucent）由 Plasma + KWin Blur 处理。
- Tiled Menu：`sidebarBackgroundColor=#B0303446` 是 **QML 自己画的 alpha**，不是 KWin blur；它能透出后面窗口，但不会模糊背景。
- 面板如果“太透明看不清”，先把 `panelOpacity` 改回 `1`（Adaptive/Opaque），不要先去动 Kvantum。

## 2. 底栏 / 右侧栏

### 2.1 底栏为什么没有运行中的窗口

底栏现在是 **Quicklaunch（固定启动器）**，不是 Task Manager。运行中的窗口不会自动出现，这是设计选择，不是坏了。
应用切换用 `Alt+Tab`，或按 `Meta` 打开 Tiled Menu。

### 2.2 Quicklaunch 图标拖不动

默认模式下面板不允许拖拽排序。**右键底栏 → 进入编辑模式（Enter Edit Mode）**，或者右键 Quicklaunch → “编辑启动器（Edit Launchers）”，在列表里拖动/增删；退出编辑模式后生效。
如果面板被锁定，先解锁 Widgets。

### 2.3 Quicklaunch 图标变成通用文档图标

`launcherUrls` 必须是 **file URL**：

```text
file:///usr/share/applications/org.kde.konsole.desktop
file:///home/ning/.local/share/applications/dev.zed.Zed.desktop
file:///var/lib/flatpak/exports/share/applications/app.zen_browser.zen.desktop
```

不要用 `applications:org.kde.konsole.desktop`；那条会显示成通用文档图标。

### 2.4 右侧栏的长度 / 厚度

右侧面板的 `height` 是**厚度**（横向宽度），`length` 是竖向长度；当前 `height=48`、`length=400`、`lengthMode=custom`。
`panelLengthMode=1` 是 Fit content；右侧栏用 `2`（Custom）才固定 600。
鼠标碰右边缘滑出；Plasma 没有原生“快捷键呼出面板”，要纯键盘得另写 KWin script，当前没做。

### 2.5 改面板后不要直接复制 applet id

`[Containments][2][Applets][3]` 这类 id 是本机 Plasmashell 生成的；换机器/重建面板后会变。复现时按 [panel-layout.md](kde/panel-layout.md) 在 GUI 里操作，或先 `kreadconfig6` 确认 id。

## 3. Tiled Menu

### 3.1 替换 Kickoff 后 plasmashell 崩了

不是 Tiled Menu 本身崩，而是 `refreshCurrentShell` / 直接改 applet 后强制刷新导致 Plasmashell 退出。
**解决**：

```bash
systemctl --user restart plasma-plasmashell.service
```

如果只是黑屏/面板消失，`systemctl --user start plasma-plasmashell.service` 即可。不要用 `plasmashell --replace` 反复硬重启；先看 `journalctl --user -u plasma-plasmashell -n 50`。

替换方式：直接改面板 applet 的 `plugin=com.github.nirwin81.tiledmenuprime` 最快，但要先备份 `plasma-org.kde.plasma.desktop-appletsrc`，并删掉旧 Kickoff 的 `[Configuration]`，否则 `Meta` 可能仍打开旧配置。

### 3.2 `Meta` 打开的是搜索页 / 不是磁贴

`defaultAppListView=TilesOnly` 时搜索框会隐藏（`SearchView.showTilesOnly` 会设置 `config.showSearch=false`）。
先点弹窗左侧的搜索按钮，或用鼠标打开一次；不要以为搜索坏了。想要每次带搜索框，改成列表视图并接受“默认不是磁贴”。

### 3.3 磁贴只剩 “Getting Started”

`tileModel` 为空或被覆盖时会显示教程。当前布局在 `tile-layout.json`，转 Base64 后填入 `tileModel`；**改配置前先备份**。
`tileModel` 是 applet 的 `[Configuration][General]` 键，不是独立文件；`settings.conf` 只是参考快照。

### 3.4 Tiled Menu 没有 Kvantum 玻璃

它是 Plasma QML 弹窗，不走 Qt Widgets/Kvantum。背景由自己的 `sidebarBackgroundColor`（`#AARRGGBB`）控制；能透出后面窗口，但不是 KWin 真模糊。
不要为了它去改 `kdeglobals`/全局主题；会影响所有 Plasma 弹窗。

### 3.5 TiledScreen 缺 `Components/Tile/Grid.qml`

之前试的 TiledScreen 包不完整，加载时缺这个文件；已经卸载。当前用 Tiled Menu Prime，不要混装两个 launcher。

## 4. Karousel（KWin 平铺）

### 4.1 依赖包名不是旧的 qml-module

Ubuntu 26.04 / Plasma 6 是：

```bash
sudo apt install qml6-module-org-kde-notifications
```

不是 `qml-module-org-kde-notifications`；装错会加载失败但不一定报得很清楚。

### 4.2 两侧留了很宽的边

Karousel 默认 `gapsOuter*=16`、`gapsInner*=8`。改 `~/.config/kwinrc`：

```ini
[Script-karousel]
gapsOuterTop=0
gapsOuterBottom=0
gapsOuterLeft=0
gapsOuterRight=0
```

改完注销/重登，或 unload/load 脚本；只改文件不重载不生效。`install.sh` 会写这 4 个键。

### 4.3 默认快捷键几乎都被 KDE 抢了

KDE 占用 `Meta+A/D/W/S`、`Meta+数字`、`Meta+R`、`Meta+Home/End`、`Meta+Shift+S` 等；Karousel 的默认 `Meta+字母` 大部分没注册上。
当前用 `karousel-shortcuts.sh` 重绑到 `Meta+Ctrl+H/J/K/L`、`Meta+Shift+H/J/K/L`、`Meta+Alt+H/L` 等；脚本会更新 KGlobalAccel 和 `~/.config/kglobalshortcutsrc`，并备份。

`Meta+Alt+L` 原本是 KDE “切换上次键盘布局”；本机只有 `us` 布局，脚本解绑它，把 L 让给“移动列”。如果你有多布局需求，改回别的键，不要直接删脚本逻辑。

### 4.4 滚到头不循环

Karousel 不是 Niri 的无限循环；`focusLeft/Right` 在边缘返回，滚动 `clampScrollX` 停住。用 `Meta+Alt+,` / `.` 跳首/末列。
这不是 bug；要循环得改上游源码。

### 4.5 新开的 Konsole 变成一个窄列

Karousel 把新窗口作为新列，宽度沿用窗口自然宽度（Konsole 约 80 列），不是“最大化”。用：

- `Meta+Alt+=` / `-` 调列宽；
- 鼠标拖窗口边缘；
- 或给 Konsole 加 window rule 让它浮窗（`tile:false`），但会失去平铺。

### 4.6 Meta 是什么键

Meta = Super = Windows 键，在左 Ctrl 和左 Alt 之间。KDE 设置里显示 Meta；`Meta+Home/End` 在小键盘上，需要关 NumLock，不建议依赖。

## 5. fcitx5 / Rime

### 5.1 候选窗还是白色（当前结论）

试过 `catppuccin-frappe-blue` 和 `default-dark`，候选窗都白；说明它不是 classicui 服务端面板，而是 **fcitx5-qt 在 Wayland 下的客户端侧面板**。`classicui.conf` / `theme.conf` 管不到它。
试过 `env -u QT_IM_MODULE ... konsole` 让 Qt 走 Wayland text-input；结果**切不了输入法**，不可用。当前接受白色，功能优先；不要再为它改 classicui 主题。

### 5.2 终端默认又变中文

`~/.config/fcitx5/config` 的 `[Behavior] ActiveByDefault` 是全局的；`ShareInputState=Program` 只在会话内按程序记忆。
当前 `ActiveByDefault=False`，并在 `.bashrc` 末尾加标记块：

```bash
# >>> dotfiles terminal input english >>>
if command -v fcitx5-remote >/dev/null 2>&1; then
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    fcitx5-remote -c >/dev/null 2>&1 && break
    sleep 0.2
  done
fi
```

新 shell 默认英文；浏览器/聊天保持自己的状态；终端要中文按 `Ctrl+Space`。删掉这 5 行就能恢复全局行为。

### 5.3 kimpanel 干扰

当前自动启动用：

```text
fcitx5 -d --replace --disable=kimpanel --ui=classicui
```

`[Addon/Kimpanel] Enabled=False` 不一定阻止它加载；`--disable=kimpanel` 才是实际保险。

### 5.4 Rime 词库 / page_size

只动 fcitx5 皮肤，不动 `~/.local/share/fcitx5/rime` 的 rime-ice（git 仓库），也不改 `menu/page_size: 9`。升级 rime-ice 用 `git pull`，不要覆盖。

### 5.5 Zen / Flatpak 输入法

Zen 是 Flatpak；如果输入法不工作，先试 `flatpak override --user --env=GTK_IM_MODULE=fcitx app.zen_browser.zen`，再重启 Zen。当前改 `qt/gtk` 环境变量前先在单窗口验证，不要全局 unset（见 5.1）。

## 6. Starship / Bash / QQ

### 6.1 Starship 报 `Unknown key: jj_bookmark`

Starship 1.22.1 不认识预设里的新版 Jujutsu 模块（`jj_bookmark`、`jj_status`）。
解决：从 `ricing/starship/starship.toml` 删除这两段；`starship prompt` 的 stderr 应无输出。升级 Starship 后再考虑加回。

### 6.2 `.bashrc` 被改坏

Starship 初始化块和终端英文块都有标记：

```text
# >>> dotfiles ...
# <<< dotfiles ...
```

只删对应标记块；不要整段覆盖 `.bashrc`。install.sh 会先备份。

### 6.3 QQ 开机网络错误

`~/.config/autostart/qq.desktop` 已改成延迟启动：

```ini
Exec=sh -c "sleep 12; exec /opt/QQ/qq"
```

`X-KDE-autostart-phase=2`。如果仍报错，先删 autostart 手动开；这是 QQ 自身启动时序，不是网络故障。备份在 `~/.dotfiles-backup-*`。

## 7. KWallet / 腾讯文档

腾讯文档是 Electron/Chromium，会经 `xdg-desktop-portal` 请求 Secret Service 打开 `kdewallet`；KWallet 密码与登录密码不一致或 PAM 未自动解锁时就会弹。
已把 `~/.config/autostart/tencentdocs-*.desktop` 改名 `.disabled-*` 避免开机弹窗；手动打开时仍可能弹一次。
**不建议**为了一个应用禁用整个 KWallet；正确做法是改 KWallet 密码为登录密码或用 PAM 自动解锁。钱包文件 `~/.local/share/kwalletd/kdewallet.kwl` 不要删。

## 8. 回滚与备份

- `install.sh` 每次备份到 `~/.dotfiles-backup-<ts>/`；`./install.sh --restore <dir>` 恢复。
- 手工改面板/主题前，至少备份：`plasmashellrc`、`plasma-org.kde.plasma.desktop-appletsrc`、`kglobalshortcutsrc`、`kdeglobals`、`konsolerc`、`kwinrc`、`fcitx5/config`、`fcitx5/conf/classicui.conf`。
- 所有 ricing 素材以仓库为准；不要直接改 `~/.local/share/konsole/*.colorscheme` 后又忘了同步回 `ricing/konsole/`。
- 切 Niri/Hyprland 时只需替换 `ricing/kde/` 与 `ricing/kwin/`，其他 ricing/编辑器可复用。

## Modern Flat（2026-11-29）

- 桌面壁纸 01、终端背景 04、锁屏 `YUKI.N> READY?` 都是**本地图片**，不提交公开仓库；路径在 `apply-modern-flat.sh` 顶部。
- Konsole `Wallpaper=` 必须是绝对路径；写 `file://` 时背景图不加载（本项目实测）。
- 锁屏要“空屏、点一下才输入密码”：`kscreenlockerrc` 的 `[Greeter] alwaysShowClock=false`、`hideClockWhenIdle=true`、`showMediaControls=false`；壁纸组 `[Greeter][Wallpaper][org.kde.image][General]`。KDE 版本不同可能仍显示用户名/密码框，不能保证完全空白。
- Papirus/Papirus-Dark 体积约 400MB，Catppuccin GTK 约 270KB；都装到用户目录，不提交仓库。
- Catppuccin 光标安装到 `~/.local/share/icons/catppuccin-frappe-blue-cursors`，在 `kcminputrc [Mouse]` 设置 32px。
- Splash 包要放到 `~/.local/share/plasma/look-and-feel/<name>`；不要用 `kpackagetool6 --type Plasma/Theme`，那会装到 `desktoptheme` 并导致 `ksplashqml` 找不到。
- `Splash.qml` 需要 `images/Logo.png`；缺图时只显示转圈。
- SDDM 是系统级：`sudo bash ricing/sddm/install-sddm.sh`；会关闭 autologin，安装前备份 `/etc/sddm.conf` 和 `20-kubuntu.conf`。
- 字体：如果 IBM Plex Sans 未安装，KDE 会回退；先用 `fc-list` 检查。

## Dolphin 整窗透明为什么不用 Kvantum

- 本机 KDE Wayland + 150% 缩放；Kvantum 1.1.5 的 `reduce_window_opacity=0` 只把窗口背景画成 alpha，Qt6 窗口表面没有真正 ARGB，Dolphin/Kate 看起来仍然实心。
- 改 `noninteger_translucency=true` 也没有解决。
- 用 KWin Window Rule：`ricing/kde/kwin-dolphin-opacity.conf`，`opacityactive=80`（80% 不透明 = 20% 透明）+ `opacityactiverule=2` + `wmclassmatch=2`；重载后重开 Dolphin。整窗透明，但没有 KWin 模糊。
- 如果要毛玻璃，需装 Force Blur KWin effect；不要同时叠 Kvantum 和规则到不同透明度，容易过透。

## 锁屏壁纸不生效（KConfig 嵌套组）

`kscreenlockerrc` 的壁纸组是 `[Greeter][Wallpaper][org.kde.image][General]`。
写配置时必须逐级传 `--group`：

```bash
kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper \
  --group org.kde.image --group General --key Image "file:///path/to.jpg"
```

不要写成单个 `--group 'Greeter][Wallpaper][org.kde.image][General'`；那会生成
`[Greeter\x5d\x5bWallpaper...]` 这种转义组，锁屏读不到，看起来仍是 Kubuntu 默认壁纸。
`ricing/apply-modern-flat.sh` 已改用 `kw_nested` 修复。
