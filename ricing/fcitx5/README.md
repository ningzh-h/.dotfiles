# fcitx5 / Rime

`catppuccin-frappe-blue/` 是 Catppuccin 官方 fcitx5 classicui 皮肤，`classicui.conf` 把字体设为 Noto Sans CJK SC 13、候选竖排。

## 为什么候选窗还是白色？

如果 `Theme=default-dark` 也仍是白色，说明候选窗不是 classicui 绘制的，而是 **Qt/GTK 客户端侧输入面板**（Wayland 下 `QT_IM_MODULE=fcitx` / `GTK_IM_MODULE=fcitx` 常见行为）。classicui 的 `theme.conf` 只影响服务端 classicui 面板，对客户端侧面板无效。

**已实测**：打开一个 unset `QT_IM_MODULE/GTK_IM_MODULE/XMODIFIERS` 的 Konsole 后，候选窗没有变深，而且**切换不了输入法**。所以“让 Qt 走 text-input、交给 classicui 画”这条路在 Konsole 上不可用；不要再全局 unset 这些变量。

**当前决定**：接受白色候选窗；功能优先。要改只能是换/改 fcitx5-qt 前端，成本高，已放弃。

## 终端默认英文

`~/.config/fcitx5/config` 的 `[Behavior] ActiveByDefault=False`，`.bashrc` 有带标记的重试块，每个新 shell 执行 `fcitx5-remote -c`（最多 10 次，每次 0.2s）；所以新 Konsole 默认英文，浏览器/聊天保持自己的状态。终端要中文按 `Ctrl+Space`。

`autostart/fcitx5-classicui.desktop` 用于以 `--disable=kimpanel --ui=classicui` 启动，避免 kimpanel 干扰；安装脚本会复制到 `~/.config/autostart/`。`[Addon/Kimpanel] Enabled=False` 不保证阻止加载，`--disable=kimpanel` 才是实际保险。

不要动 rime-ice 词库和 `menu/page_size: 9`。
