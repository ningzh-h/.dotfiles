# fcitx5 / Rime

`catppuccin-frappe-blue/` 是 Catppuccin 官方 fcitx5 classicui 皮肤，`classicui.conf` 把字体设为 Noto Sans CJK SC 13、候选竖排。

## 为什么候选窗还是白色？

如果 `Theme=default-dark` 也仍是白色，说明候选窗不是 classicui 绘制的，而是 **Qt/GTK 客户端侧输入面板**（Wayland 下 `QT_IM_MODULE=fcitx` / `GTK_IM_MODULE=fcitx` 常见行为）。classicui 的 `theme.conf` 只影响服务端 classicui 面板，对客户端侧面板无效。

可选验证：打开一个不带这些环境变量的 Konsole（`env -u QT_IM_MODULE -u GTK_IM_MODULE -u XMODIFIERS konsole`），在窗口里输入拼音，观察候选窗是否变成 classicui 的深色。如果变深，就让 Konsole 等 Qt 应用走 Wayland text-input；如果仍白，则当前 fcitx5-qt 客户端面板没有可用主题，需要改前端/接受系统样式。

`autostart/fcitx5-classicui.desktop` 用于以 `--disable=kimpanel --ui=classicui` 启动，避免 kimpanel 干扰；安装脚本会复制到 `~/.config/autostart/`。
