# Ricing assets

这些文件是安装到用户目录的“素材”，由根目录 `install.sh` 复制或链接。

| 目录 | 来源 | 说明 |
| --- | --- | --- |
| `kde/` | [catppuccin/kde](https://github.com/catppuccin/kde) | 官方 `CatppuccinFrappeBlue.colors`，未改色值 |
| `kde/panel-layout.md` | 本机布局记录 | 底栏 Quicklaunch + 右侧时钟/托盘；含手动复现步骤 |
| `kde/panel-right.conf` | 本机右侧面板快照 | Panel 27：右侧竖条、厚度 48、Auto Hide、时钟/托盘 |
| `kde/tiledmenu/settings.conf` | 本机 Tiled Menu 配置 | 侧栏底色/透明 tile/圆角/弹窗尺寸；`tileModel` 由 `tile-layout.json` 生成 |
| `konsole/` | 本机配置 | 官方 Frappé 方案；`Blur=true`、`Opacity=0.75`，并新增 `ning.profile` |
| `fcitx5/` | [catppuccin/fcitx5](https://github.com/catppuccin/fcitx5) | Frappé Blue 皮肤；字体 Noto Sans CJK SC 13；当前白色候选窗是客户端侧，见 README |
| `starship/` | [starship.rs](https://starship.rs/presets/catppuccin-powerline) | Catppuccin Powerline 预设；palette 改为 `catppuccin_frappe`；已移除 1.22.1 不支持的 jj 模块 |
| `zen/` | [catppuccin/zen-browser](https://github.com/catppuccin/zen-browser) | Frappé Blue 的 userChrome/userContent/logo |
| `yakuake/` | 本机配置 | Yakuake 自启 desktop 文件 |
| `kwin/` | [peterfajdiga/karousel](https://github.com/peterfajdiga/karousel) | 构建好的 KWin 滚动平铺脚本包（0.18，GPLv3） |
| `kde/tiledmenu/` | [nirwin81/plasma-applet-tiledmenu-prime](https://github.com/nirwin81/plasma-applet-tiledmenu-prime) | 弹窗式 Tiled Menu 包（1.3.0，GPL-2.0+）；布局见 `tile-layout.json`，配置快照见 `settings.conf` |

## 文档入口

- 当前值、问题和结论：[`TROUBLESHOOTING.md`](TROUBLESHOOTING.md)
- 面板布局：[`kde/panel-layout.md`](kde/panel-layout.md)
- Karousel 日常键：[`kwin/CHEATSHEET.md`](kwin/CHEATSHEET.md)
- fcitx5 白色候选窗：[`fcitx5/README.md`](fcitx5/README.md)

## 许可

Catppuccin 相关素材均为 MIT License，版权归 Catppuccin 贡献者所有。Starship 预设随 Starship 项目发布（ISC License）。Karousel 为 GPLv3，许可证随包放在 `kwin/karousel/LICENSE`；Tiled Menu 为 GPL-2.0-or-later，许可证在 `kde/tiledmenu/LICENSE`。Vim 的 Catppuccin Frappé 单文件配色为 MIT，许可证放在 `vim/colors/LICENSE.catppuccin`。本仓库只做个人配置整合，不主张这些素材的版权。

## 维护约定

- 不在安装后的目标目录里直接改；改这里，再跑 `./install.sh`。
- `kde/` 只放配色方案；不引入完整全局主题、Aurorae 窗口装饰、图标或光标，保持可回退。
- 换主题时优先替换 `ricing/` 下对应文件，并同步更新 `install.sh` 里的文件名。
