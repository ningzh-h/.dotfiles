# Konsole / Yakuake

当前方案：**04 惠惠独立背景**。

- `catppuccin-frappe-terminal.colorscheme`：`Opacity=0.85`、`Blur=true`、`Wallpaper=/home/ning/Pictures/ricing-shortlist/04-megumin-gray.webp`（绝对路径）、`FillStyle=Stretch`、`WallpaperOpacity=0.55`。
- `ning.profile`：`ColorScheme=catppuccin-frappe-terminal`、`Font=Hack Nerd Font Mono,12`、`LineSpacing=0`、`TerminalMargin=0`。
- 旧的无图透明方案 `catppuccin-frappe-transparent.colorscheme` 仍保留作 fallback；`install.sh` 会同时复制两个 scheme，但默认 profile 指向 terminal。

## 常见坑

- `ColorScheme` 必须写文件名 stem（小写 `catppuccin-frappe-terminal`），不是 `Description`。
- `Wallpaper=` 必须是绝对路径；写 `file://` 时 Konsole 不加载图片。
- 透明/背景在 color scheme 的 `[General]` 里，profile 里只写 profile 不会生效。
- `LineSpacing`/`TerminalMargin` 不为 0 会在底部多出一条空白。
- 旧窗口不会自动换；新开 Konsole 或重启 Yakuake 才看到。
- Yakuake 复用 `ning.profile`；`~/.config/yakuakerc [Desktop Entry] DefaultProfile` 也要指向它。
- `WallpaperOpacity` 太高会压字；0.55 是当前可读值；觉得太花可降到 0.4。

## 换壁纸（三种层次，别混）

终端壁纸由 **color scheme** 的 `[General]` 控制，不是 profile。profile 只决定「用哪个 color scheme」。

### 1. 只换背景图（最常用）

编辑 `ricing/konsole/catppuccin-frappe-terminal.colorscheme`：

```ini
Wallpaper=/absolute/path/to/your-image.png
WallpaperOpacity=0.55      # 0.3–0.7 之间比较能读字
FillStyle=Stretch          # Tile / Center / Stretch / Zoom
WallpaperFlipType=NoFlip
```

然后同步到安装位置并开新窗口：

```bash
cp ricing/konsole/catppuccin-frappe-terminal.colorscheme ~/.local/share/konsole/
# 新开一个 Konsole，或重启 Yakuake
```

注意：

- **路径必须绝对**，写 `file://` 不会加载；
- 图片不是 16:10 时会拉伸/裁切，用 `FillStyle` 选 `Tile`/`Center`/`Zoom` 调整；
- 想让图片更淡就降 `WallpaperOpacity`；想更清楚就升，但过高会压字。

### 2. 不要图片，只留半透明 + 模糊

把 `Wallpaper` 留空，调 `Opacity` + `Blur`：

```ini
Wallpaper=
Opacity=0.75
Blur=true
```

这是「透出桌面壁纸」的方案；模糊由 KWin 合成器提供，Konsole 自己的 `Blur=true` 只是声明。

### 3. 图形界面改（不想动文件）

Konsole 菜单：**设置 → 编辑当前配置方案（Edit Current Profile）→ 外观（Appearance）→ 编辑（Edit）**，里面就是同一组值：背景图、缩放方式、背景透明度。改完点应用，新窗口生效。

### 常见错误

- 改的是 `~/.local/share/konsole/*.profile` 里的 `Wallpaper`：不生效，壁纸不在这里。
- 改完旧窗口不变：Konsole 不会热重载 color scheme，开新窗口或重启 Yakuake。
- Yakuake 没变：它是独立进程，`yakuake` 里也要用同一个 profile（`~/.config/yakuakerc` 的 `DefaultProfile`）。
