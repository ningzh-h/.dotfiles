# Starship

`starship.toml` 来自 Starship 官方 `catppuccin-powerline` 预设，palette 改成 `catppuccin_frappe`。

## 安装

```bash
sudo apt install starship
./install.sh --no-kde --no-konsole --no-yakuake --no-rime --no-zen --no-karousel
```

`install.sh` 会把仓库里的 `starship.toml` 符号链接到 `~/.config/starship.toml`，并在 `~/.bashrc` 追加带标记的：

```bash
eval "$(starship init bash)"
```

## 常见坑

- Starship 1.22.1 不认识预设里的新版 Jujutsu 模块（`jj_bookmark`、`jj_status`），会报 `Unknown key`；已从本仓库文件删掉这两段。升级 Starship 后再考虑加回。
- 不要整段覆盖 `.bashrc`；只删/改 `# >>> dotfiles ...` 标记块。
- 没有 Nerd Font 时 powerline 符号会乱码；本机用 Hack Nerd Font Mono。

更多见 [`../TROUBLESHOOTING.md`](../TROUBLESHOOTING.md)。
