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
