# Yakuake

Yakuake 是 Konsole KPart 下拉终端，直接复用 Konsole 的 `ning.profile`：

- `org.kde.yakuake.desktop` 放到 `~/.config/autostart/`，登录后自动拉起。
- `~/.config/yakuakerc`：`[Desktop Entry] DefaultProfile=ning.profile`，`Appearance.Translucency=true`。
- 没有装 Yakuake 时，`install.sh` 会跳过。

## 常见坑

- 只改 Konsole profile 不够；Yakuake 自己的 `DefaultProfile` 也要指向 `ning.profile`。
- 重启 Yakuake 才看到新的透明/间距；旧窗口不会自动换。
- 不想开机自启就删 `~/.config/autostart/org.kde.yakuake.desktop`；需要时手动开。
- 它是 Qt/Konsole KPart，透明走 Konsole color scheme，不走 Kvantum。

更多见 [`../TROUBLESHOOTING.md`](../TROUBLESHOOTING.md)。
