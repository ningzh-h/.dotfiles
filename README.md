# dotfiles

ningzh-h 的个人配置仓库。当前由 `install.sh` 管理 Neovim、Vim，以及一套 Catppuccin Frappé 的 KDE 桌面 ricing。

## 编辑器定位

| 工具 | 定位 | 策略 |
| --- | --- | --- |
| Kate | 临时文本 / 快速脚本 | 不在此仓库管理 |
| Zed | 远程与项目开发 | 不在此仓库管理 |
| Neovim | 终端主力，本地项目/脚本 | 美观 + 实用，尽量精简 |
| Vim | 终端单文件编辑 | 零插件，只保留必要功能与熟悉键位 |
| vi / nano | 权限受限场景 | 保持系统默认 |

bash 别名采用两层结构：`bash/.bash_aliases` 放通用别名并纳入仓库；`bash/.bash_aliases.local` 放本机 AppImage/源码目录/venv 路径，已被 `.gitignore` 忽略，不会上传。tmux 由你单独维护。

## 安装

前置依赖（用户级，不需要 sudo）：

- Neovim 0.11+、Vim 9
- `git`、`curl`、`ripgrep`、`fdfind`（Ubuntu 的 fd 包）
- Node.js/npm，以及 `tree-sitter-cli` 0.25.x（nvim-treesitter `master` 需要）：

```bash
npm install -g tree-sitter-cli@0.25.10
```

- 可选：`starship`、`yakuake`（见下方系统级步骤）

先看会做什么：

```bash
./install.sh --dry-run
```

正式安装：

```bash
./install.sh
```

脚本只做用户级操作，不调用 `sudo`，也不会重启任何图形程序。已有目标会备份到 `~/.dotfiles-backup-<时间戳>/`。

可选开关：

```bash
./install.sh --no-kde        # 不换 KDE 配色
./install.sh --no-konsole    # 不装 Konsole 方案
./install.sh --no-yakuake    # 不碰 Yakuake
./install.sh --no-rime       # 不装 fcitx5/Rime 皮肤
./install.sh --no-zen        # 不装 Zen 主题
./install.sh --no-starship   # 不装 Starship 配置
./install.sh --no-karousel    # 不装 KWin 平铺
./install.sh --no-panel       # 不改底部面板
./install.sh --no-tiledmenu   # 不改 Tiled Menu
./install.sh --no-kvantum     # 不启用 Qt 应用玻璃
./install.sh --no-modern      # 不改 Modern Flat 外观
```

需要你手动执行的系统级步骤：

```bash
sudo apt install starship yakuake
# SDDM 主题（会关闭 autologin，需要 sudo）
sudo bash ricing/sddm/install-sddm.sh
```

重启 Konsole / Yakuake / Zen，或执行 `fcitx5 -r` 让输入法皮肤生效。

首次在新机器上启动 Neovim 后：

```vim
:Lazy sync
:Lazy load nvim-treesitter
:TSInstall python lua vim vimdoc bash javascript typescript tsx html css json yaml markdown markdown_inline dart latex bibtex astro rust c cpp
:Mason
```

Mason 里装 README 列出的服务器（共 13 个：pyright、ruff、lua_ls、ts_ls、cssls、html、jsonls、bashls、vimls、texlab、clangd、astro、rust-analyzer；装 Flutter SDK 后自动加 dartls）。当前机器已经装好，不需要重复执行。

若某个 parser 一直下载失败（`Error during download`），可以手动编译：clone 对应的 `tree-sitter-*` 仓库，然后

```bash
cc -O2 -shared -fPIC -Isrc src/parser.c -o ~/.local/share/nvim/lazy/nvim-treesitter/parser/<lang>.so
```

带扫描器的语言（如 Rust）再加一个 `src/scanner.c`。



回滚：

```bash
./install.sh --restore ~/.dotfiles-backup-<时间戳>
```

## Modern Flat 外观

当前视觉基线是 **Modern Flat / Fluent + Catppuccin Frappé**，用户级配置由 `ricing/apply-modern-flat.sh` 负责，`install.sh` 末尾会自动调用（`--no-modern` 可跳过）。

| 层 | 当前值 |
| --- | --- |
| 桌面壁纸 | `01-starry-blue.jpg`（深蓝星空；本地素材，不入库） |
| 终端 | Konsole/Yakuake 用 `04-megumin-gray.webp` 作独立背景；`catppuccin-frappe-terminal.colorscheme`，`Opacity=0.85`、`Blur=true`、`WallpaperOpacity=0.55`、Hack 12 |
| UI 字体 | IBM Plex Sans 11；面板时钟 IBM Plex Sans 14/600 |
| 图标 | Papirus-Dark（本地安装） |
| 光标 | Catppuccin Frappé Blue 32px |
| 锁屏 | 黑底 `YUKI.N> READY?` 空屏；无时钟/媒体控件，点击后才显示密码框 |
| GTK | Catppuccin Frappé Blue |
| Splash | Catppuccin Frappé Blue（`ksplashqml`） |
| SDDM | Catppuccin Frappé Blue；`ricing/sddm/install-sddm.sh` 安装并关闭 autologin |

`ricing/apply-modern-flat.sh` 只改用户级文件，不 sudo、不重启；壁纸/图标/字体/终端背景是本地图片与主题，不提交到公开仓库。SDDM 属于系统级，脚本需要你手动执行。

## Neovim

目录：

```text
nvim/
├── init.lua
└── lua/
    ├── config/{options,keymaps,autocmds,lazy,lsp,cheatsheet}.lua
    └── plugins/{colorscheme,ui,filetree,telescope,treesitter,
                 lsp,completion,git,markdown,csv,editing}.lua
```

### 插件（22 个仓库）

- 基础：lazy.nvim、catppuccin
- 界面：lualine、bufferline、indent-blankline、dashboard-nvim、nvim-web-devicons
- 文件/搜索：nvim-tree、telescope + plenary
- 语言：nvim-treesitter（`master`，兼容 Nvim 0.11）、nvim-lspconfig、mason.nvim、mason-lspconfig
- 补全：blink.cmp（1.x）+ friendly-snippets
- 编辑手感：nvim-autopairs（自动补括号）、rainbow-delimiters.nvim（嵌套括号着色）、nvim-surround（ys/cs/ds 包一层/改包围/拆包围）
- Git：gitsigns.nvim
- Markdown：render-markdown.nvim
- CSV：rainbow_csv
- 快捷键速查：`nvim/lua/config/cheatsheet.lua`，`<Space>?` 打开浮窗；原生 `matchparen` 已启用

刻意没有装：nvim-cmp 全家桶、noice/nui/notify、colorizer、fzf-lua、fugitive、conform。Zed 已经覆盖了重型项目开发，这里不重复造一套 IDE。

### 语言支持

- Python：pyright + ruff（只做诊断，不做格式化）
- Web：ts_ls、cssls、html、jsonls、bashls
- Astro：astro-ls（配合 ts_ls，需要项目里或全局有 TypeScript）
- LaTeX / BibTeX：texlab（`latexmk` 已装，texlab 可直接编译）
- Rust：rust-analyzer（要求 `cargo` 在 PATH 中；工具链装在 `~/.cargo/bin` 也能识别）
- C / C++：clangd（靠项目根的 `compile_commands.json` 得到精确跳转，没有也能做基础补全）
- Lua / VimScript：lua_ls、vimls
- Flutter：装了 `dart` 后可执行文件存在时自动启用 dartls；未装则保持休眠
- Markdown：treesitter + render-markdown
- CSV/TSV：rainbow_csv

LSP 由 Mason 安装。首次打开对应文件后可在 `:Mason` 里查看/补装；网络不好时按 `R` 重试，不影响编辑器启动。
Rust 的 `rust-analyzer` 用 Mason 的独立二进制，优先于 `~/.cargo/bin` 里的 rustup 代理。

### 常用键位

leader 是空格。

| 键 | 作用 |
| --- | --- |
| `;` | 进入命令行 |
| `jk` | 退出插入模式 |
| `H` / `L` | 行首 / 行末 |
| `U` | 重做 |
| `Ctrl-z` | 全选 |
| `Ctrl-e` / `Ctrl-y` | 快速滚动两行 |
| `Ctrl-h/j/k/l` | 窗口间移动 |
| 插入模式 `Ctrl-h/j/k/l` | 方向键 |
| `jk` / 插入 `Ctrl-o` | 退出插入 / 下方新行 |
| `<Space>j` | 下方新行 |
| `<Space>/` | 关闭搜索高亮 |
| `<Space>e` | 文件树 |
| `<Space>ff/fg/fb/fr/fh/fd` | 文件/全文/缓冲区/最近/帮助/诊断 |
| `<Space>bd/bn/bp` | 关闭/下一个/上一个缓冲区 |
| `]h` / `[h` | 下一个/上一个 git hunk |
| `<Space>hp/hs/hr/hb` | 预览/暂存/重置/行 blame |
| `gd` `gI` `gr` `K` | 定义/实现/引用/悬浮文档 |
| `<Space>ca/rn/cd` | 代码操作/重命名/行诊断 |
| `<Space>?` | 打开快捷键速查浮窗（`q`/Esc 关闭） |
| `<Space>mp` / `<Space>mP` | Markdown 渲染开关 / 侧边预览 |
| `ys` / `cs` / `ds` | 添加 / 修改 / 删除包围（nvim-surround） |
| `%` | 跳转匹配括号（原生 matchparen 高亮） |

### 外观

- Catppuccin Frappé，透明背景、圆角浮窗、`winblend=8`
- 不启用动画，`smoothscroll=false`
- 终端真正的毛玻璃来自 Konsole 的 `Opacity=0.75` + `Blur=true`；Neovim 只做透明，不做真实模糊

### 维护

- 改配置请改仓库里的文件，不要改 `~/.config/nvim` 指向的目标之外的内容；部署后它是符号链接。
- bash 通用别名改 `bash/.bash_aliases`；本机路径改 `bash/.bash_aliases.local`（已忽略，不要提交）。
- 插件升级：`:Lazy sync`，确认无误后提交 `nvim/lazy-lock.json`。
- 健康检查：`:checkhealth`、`:Mason`；treesitter 用 `:checkhealth nvim-treesitter` 或 `:TSUpdate` 查看/更新。
- 如果插件目录被中断弄脏：`:Lazy clean`，必要时删掉 `~/.local/share/nvim/lazy` 后重跑安装。

## Vim

单文件 `vim/.vimrc`，零插件：

- 保留原大配置的 UI/编辑习惯：行号、相对行号、搜索高亮、`showmatch`、`backspace`、持久撤销
- 配色换成 Catppuccin Frappé（`vim/colors/catppuccin_frappe.vim`，MIT，来源见该目录 README）；Vim 仍然是零插件，只是多了一个单文件 colorscheme
- 保留你熟悉的 only_keymap 键位：`;`、`jk`、`H/L`、`Ctrl-h/j/k/l`、`Ctrl-e/y`、`Ctrl-z`、`U`、`<Space>j`、插入 `Ctrl-o` 等
- 删除 NERDTree、coc、ale、lightline、easymotion、goyo、limelight、vimtex、markdown 插件配置，以及 F4/F5/F9 和自动文件头
- 修正旧问题：`:nohls`→`:nohlsearch`、`bg18030`→`gb18030`、`noshowmode`→`showmode`、无 `+clipboard` 时不再强行设置 clipboard
- `textwidth=80` 保留给 `gq`，但去掉了自动换行（`formatoptions-=t`）
- Web/Dart/YAML 2 空格，Python/Lua/Shell/Vim 4 空格，Makefile 使用 tab

## KDE / 终端 ricing

先看 [Ricing 踩坑记录](ricing/TROUBLESHOOTING.md)：透明、面板、Tiled Menu、Karousel、Rime 的实际问题和结论都在那里。

```text
ricing/
├── README.md                  # 资产表、来源、维护约定
├── TROUBLESHOOTING.md         # 这一轮踩过的坑与结论
├── kde/                       # 配色、面板、Tiled Menu
│   ├── README.md
│   ├── CatppuccinFrappeBlue.colors
│   ├── panel-dock.conf / panel-right.conf / panel-layout.md
│   ├── apply-panel-dock.py
│   └── tiledmenu/             # 包 + settings.conf + tile-layout.json
├── konsole/                   # 透明方案 + ning.profile
├── fcitx5/                    # 皮肤、classicui、autostart、白色候选窗说明
├── yakuake/                   # 自启 desktop
├── starship/                  # 提示符
├── zen/                       # Flatpak Zen 主题
└── kwin/                      # Karousel 包、README、CHEATSHEET、快捷键脚本
```

- **KDE**：只换全局配色，Breeze 窗口装饰、图标、光标、壁纸都不动，方便随时回退。
- **Konsole / Yakuake**：同一套 Frappé 半透明方案，Yakuake 复用 `ning.profile`；install.sh 会写入 `~/.config/autostart/org.kde.yakuake.desktop`，登录后自动拉起。
- **Starship**：Catppuccin Powerline 预设，palette 改为 `catppuccin_frappe`；只追加带标记的初始化块到 `.bashrc`。
- **Rime/fcitx5**：皮肤文件已放好，但当前 Wayland 下候选窗是 fcitx5-qt 客户端侧面板，**白色候选窗无法用 classicui 主题改**（已验证 `default-dark` 也一样）；详见 [`ricing/fcitx5/README.md`](ricing/fcitx5/README.md) 和踩坑记录。终端默认英文由 `ActiveByDefault=False` + `.bashrc` 标记块保证。
- **Zen**：复制 userChrome/userContent 到当前 profile 的 `chrome/`，并设置 `toolkit.legacyUserProfileCustomizations.stylesheets`。
- **Zed**：保持你现有配置，不改主题与键位。

## 底部面板 / 轻量玻璃

当前是**极简底部 Dock + 右侧自动隐藏系统栏**，不加上顶栏。

- 底栏只放 Tiled Menu 按钮和 Quicklaunch 固定应用（Konsole/Zed/Zen/Dolphin/Kate/Neovim）；Pager、任务管理器、Show Desktop、系统托盘、数字时钟都已移走。底栏 Fit content、居中、Auto Hide、Translucent，厚度 54px。
- Quicklaunch 普通模式拖不动图标是正常的：要右键底栏进入编辑模式，或右键 Quicklaunch → “编辑启动器”里排序。`launcherUrls` 必须用 `file:///...desktop`，用 `applications:` 会变成通用文档图标。
- 右侧竖栏放数字时钟 + 系统托盘（网络/声音/蓝牙/亮度/输入法/通知），厚度 48px、长度 600px、Auto Hide、Translucent；鼠标碰右边缘滑出，没有快捷键。
- 运行中的窗口不显示在底栏，用 `Alt+Tab` 或 `Meta` 打开 Tiled Menu。
- 细节和复现步骤见 [`ricing/kde/panel-layout.md`](ricing/kde/panel-layout.md)。
- `install.sh` 仍只写底栏 Dock 的 view 属性；Quicklaunch 和右侧栏需要按 `panel-layout.md` 手动补。若 Auto Hide 把时钟藏得太干净，把底栏 `panelVisibility` 改成 `2`（Dodge Windows）即可；恢复旧面板用安装备份。

## 启动器（Tiled Menu）

把 Kickoff 换成了 Tiled Menu Prime（Windows 10 大磁贴、弹窗式、支持 `Meta` 直接打开）。
插件包在 `ricing/kde/tiledmenu/`，本机当前是 11 个磁贴（Konsole/Zed/Zen/Dolphin/Kate/Neovim + QQ/微信/腾讯文档/设置/系统监视器），布局快照在 `ricing/kde/tiledmenu/tile-layout.json`，其他配置快照在 `settings.conf`。安装：

```bash
kpackagetool6 --type Plasma/Applet --install ricing/kde/tiledmenu/package
```

然后在面板编辑模式里把 Kickoff 换成 “Tiled Menu”（或直接替换 applet 的 `plugin=`）。
`Meta` 的 `activate application launcher` 不用改；它声明了 `org.kde.plasma.launchermenu`。
它是 Plasma QML 弹窗，**不走 Kvantum**；背景/侧栏跟随 Plasma 颜色，tile 透明由
`defaultTileTransparent=true` 控制。想看搜索框时点弹窗侧栏的搜索按钮（`TilesOnly` 视图会隐藏输入框）。

替换 Kickoff 时不要直接 `plasmashell --replace`：改 applet 后可能触发 Plasmashell 退出，用 `systemctl --user restart plasma-plasmashell.service` 恢复；先备份 `plasma-org.kde.plasma.desktop-appletsrc`。完整坑见 [`TROUBLESHOOTING.md`](ricing/TROUBLESHOOTING.md)。

Kvantum 主题已放在 `ricing/kvantum/`，但引擎需要手动装：

```bash
sudo apt install qt-style-kvantum qt-style-kvantum-themes
./install.sh --no-kde --no-konsole --no-yakuake --no-rime --no-zen --no-starship --no-karousel --no-panel
```

主题里 `reduce_window_opacity=30`、`transparent_dolphin_view=true`；装完注销重登，Qt 应用才会用半透明主题；撤销把 `widgetStyle` 改回 `Breeze`。Tiled Menu/Plasma 弹窗不走 Kvantum。

## KWin 平铺（Karousel）

已选 Karousel（滚动平铺，单屏横向列，不会自动循环）。构建产物在 `ricing/kwin/karousel/`，说明见 `ricing/kwin/README.md`，日常操作看 [`ricing/kwin/CHEATSHEET.md`](ricing/kwin/CHEATSHEET.md)。install.sh 会把四边 `gapsOuter*` 设为 `0`，窗口之间保留 8px，并用 `ricing/kwin/karousel-shortcuts.sh` 只保留焦点/移动窗口/移动列/首末列/滚动/列宽/浮动几组键位，避开 KDE 默认的 `Meta+A/D/W/S`、`Meta+数字`、`Meta+R` 等。数字跳列、预设宽度循环/最大/最小、堆叠、挤列、居中、屏幕切换不再绑定，列宽只保留 `Meta+Alt+=` / `-`；`Meta+Alt+L` 原本被 KDE 键盘布局切换占用，脚本会备份配置后解绑它（本机只有 `us` 布局），把 L 让给“移动列”。

它依赖 `qml6-module-org-kde-notifications`，需要你自己安装：

```bash
sudo apt install qml6-module-org-kde-notifications
./install.sh --no-kde --no-konsole --no-yakuake --no-rime --no-zen --no-starship
```

装完重启 KWin 或注销。若之后 KDE 重置了快捷键，重新运行 `./ricing/kwin/karousel-shortcuts.sh`；KDE 默认键仍然保留，不再和 Karousel 抢。详见 `ricing/kwin/README.md`。

## 常见问题 / 调整

### 底栏固定应用怎么改

右键底栏的 Quicklaunch 区域 → “编辑启动器”（Edit Launchers），增删 `.desktop`，拖动可排序；
也可以把 Dolphin 里的 `.desktop` 拖进去。`Meta` 仍是 Tiled Menu，不跟 Quicklaunch 绑定。
运行中的窗口不显示在底栏，这是 Quicklaunch（固定启动器）与 Task Manager 的区别。

### QQ 开机自启后网络错误

`~/.config/autostart/qq.desktop` 已改成延迟 12 秒启动：
`Exec=sh -c "sleep 12; exec /opt/QQ/qq"`。下次登录如果仍报错，直接删掉这个 autostart 文件，
需要时手动开 QQ；备份在 `~/.dotfiles-backup-20261129-013600/files/.config/qq.desktop`。
这是应用自身的启动时序问题，不是网络坏了。

### Konsole / Yakuake / Dolphin 为什么还是实的

- Konsole/Yakuake：`[General] Opacity=0.75`、`Blur=true`；旧窗口不会自动换，**新开 Konsole 窗口**或重启 Yakuake 才看得到。若还不行，在 Konsole 的 Profile → Appearance 里确认 Color scheme 是 `catppuccin-frappe-transparent`，并勾选 Blur background。
- Dolphin/Qt：Kvantum 主题必须显式开启 `translucent_windows=true`、`blurring=true`；Dolphin 还要 `transparent_dolphin_view=true`（已加）。改完重新 `kvantummanager --set catppuccin-frappe-blue`，并重开 Dolphin。Qt 样式要**注销重登**才完全换掉；已有窗口不会变。
- KWin 的 blur effect 已加载；Tiled Menu 是 Plasma QML，自己的 alpha，不是 Kvantum。

## 透明与毛玻璃

- Konsole 方案里 `[General] Opacity=0.75`、`Blur=true`，KWin 的 blur effect 已加载；已经打开的旧 Konsole 窗口不会自动换 profile，新开窗口或手动切到 `ning` 才生效。
- Neovim 的 `transparent_background=true` 只是把背景变透明，真正模糊来自 Konsole + KWin；它不会让编辑器本身产生毛玻璃。
- 这不是 KDE 全局主题决定的。全局主题只管窗口装饰/配色；当前仍保留 Breeze 装饰。若要所有 Qt 窗口都毛玻璃，需要额外引入 Kvantum 或半透明全局主题，属于下一阶段。

## Rime / fcitx5

- 皮肤与 `classicui.conf` 已装，但**白色候选窗不是 classicui**：试过 `default-dark` 仍白；去掉 `QT_IM_MODULE` 会让 Konsole 切不了输入法。当前接受白色，功能优先；不要再改 `theme.conf` 试图染白窗。
- `ActiveByDefault=False`，`.bashrc` 有带标记的重试块，每个新 shell 执行 `fcitx5-remote -c`，所以终端默认英文；浏览器/聊天保持自己的状态，终端要中文按 `Ctrl+Space`。
- 自动启动用 `fcitx5 -d --replace --disable=kimpanel --ui=classicui`；`[Addon/Kimpanel] Enabled=False` 不保证阻止加载。
- 不动 rime-ice 词库与 `page_size=9`。
- 详见 [`ricing/fcitx5/README.md`](ricing/fcitx5/README.md) 与 [`TROUBLESHOOTING.md`](ricing/TROUBLESHOOTING.md)。

## 腾讯文档 / KWallet 弹窗

- 腾讯文档是 Electron/Chromium 应用，会通过 `xdg-desktop-portal` 请求 Secret Service 来保存登录态；KWallet 未自动解锁时，就会弹“应用程序 xdg-desktop-portal 请求打开密码库 kdewallet”。这不是腾讯文档独有的行为，任何 Electron/Chromium 应用都可能触发。
- 已把 `~/.config/autostart/tencentdocs-*.desktop` 改名为 `.disabled-<时间>`，避免开机时由它触发弹窗；如果应用内部还有“开机启动”开关，也请在应用设置里关掉。手动打开腾讯文档时仍可能弹一次。
- KWallet 密码与登录密码不一致、或 PAM 没配置自动解锁时才会弹。要彻底消除，可在 KWallet Manager 里把钱包密码改成登录密码（或使用 PAM 自动解锁）；不建议为了一个应用禁用整个 KWallet。钱包本身没有丢，`~/.local/share/kwalletd/kdewallet.kwl` 还在。

## Ricing 记录

这套配置是怎么一步步变成现在这样的，写在 [`docs/`](docs/README.md)：

1. [先划分角色，再选工具：NeoVim 与 Vim 的重构](docs/01-editor-layer.md)
2. [玻璃不是一种颜色：终端、Dock 与 KDE 视觉层](docs/02-terminal-and-glass.md)
3. [从编辑器到登录界面：Shell、输入法、浏览器与系统外观](docs/03-desktop-shell-and-login.md)
4. [Ricing 的工程化：分层、回滚与踩坑记录](docs/04-engineering-and-pitfalls.md)

文章讲“为什么这样选”，具体值以 `ricing/` 和脚本为准；公开内容已去掉用户名、主机名、账号、私有路径与个人壁纸。

## 后续

- 视觉资产（壁纸、图标、光标、字体、Kvantum、GTK、splash、SDDM、锁屏）都在 `ricing/`，可整体替换或单独回退。
- README 和 `docs/` 会随配置一起维护。

### 参考

- [Panel Colorizer](https://github.com/luisbocanegra/plasma-panel-colorizer)：底边 Dock 面板的透明/配色；原生 Translucent 不够时再引入。
- [Kvantum](https://github.com/tsujan/Kvantum)：Qt 应用毛玻璃主题引擎；主题已 vendored，引擎装好后由 install.sh 启用。
- [KDE Plasma 6 美化方案](https://blog.sotkg.com/2025/08/kde-customization)、[KDE 终极美化指南](https://hujiekang.top/posts/kde-customization/)：上/下面板布局与 Kvantum 毛玻璃思路。
