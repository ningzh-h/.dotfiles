# Zen Browser（Flatpak）

主题文件来自 Catppuccin Zen Browser 的 Frappé Blue：

- `userChrome.css`、`userContent.css`、`zen-logo-frappe.svg` 复制到当前 profile 的 `chrome/`。
- Flatpak 当前 profile：`~/.var/app/app.zen_browser.zen/.zen/<profile>/chrome/`。
- 需要 `toolkit.legacyUserProfileCustomizations.stylesheets=true`；`install.sh` 写 `user.js`，但 Zen 要重启后才读。
- 不要覆盖 `zen-themes.css`（商店主题用）。

## 常见坑

- Flatpak 的 profile 名不一定是 `Default`；先看 `profiles.ini`/`installs.ini`，不要硬编码。
- 只复制 CSS 不重启 Zen 不会变；`about:config` 也能验证 pref。
- 输入法候选窗白色与 fcitx5-qt 客户端面板有关，换 Zen 主题不会修它；见 [`../fcitx5/README.md`](../fcitx5/README.md)。
- Flatpak 输入法如果失灵，先试 `flatpak override --user --env=GTK_IM_MODULE=fcitx app.zen_browser.zen`，不要全局 unset。

更多见 [`../TROUBLESHOOTING.md`](../TROUBLESHOOTING.md)。
