# Konsole / Yakuake

透明 Frappé 方案：

- `catppuccin-frappe-transparent.colorscheme`：官方 Frappé 16 色，`[General] Blur=true`、`Opacity=0.75`。
- `ning.profile`：`ColorScheme=catppuccin-frappe-transparent`、Hack Nerd Font Mono 11、`LineSpacing=0`、`TerminalMargin=0`。
- `install.sh` 会复制到 `~/.local/share/konsole/`，并写 `~/.config/konsolerc [Desktop Entry] DefaultProfile=ning.profile`。

## 常见坑

- `ColorScheme` 必须写**文件名 stem**（小写 `catppuccin-frappe-transparent`），不是 `Description`。
- 透明在 color scheme 的 `[General]` 里，profile 里只写 profile 不会生效。
- `LineSpacing`/`TerminalMargin` 不为 0 会在底部多出一条空白，看起来像没贴边。
- 旧窗口不会自动换；新开 Konsole 或重启 Yakuake 才看到。
- Yakuake 复用同一个 `ning.profile`；`~/.config/yakuakerc` 的 `[Desktop Entry] DefaultProfile` 也要指向它。
- 0.75 比较明显；如果读代码吃力，改回 0.85，并同步改仓库文件后再跑 `install.sh`。

更多见 [`../TROUBLESHOOTING.md`](../TROUBLESHOOTING.md)。
