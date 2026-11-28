# dotfiles

ning 的个人配置仓库。当前由 `install.sh` 管理 Neovim、Vim，以及一套 Catppuccin Frappé 的 KDE 桌面 ricing。

## 编辑器定位

| 工具 | 定位 | 策略 |
| --- | --- | --- |
| Kate | 临时文本 / 快速脚本 | 不在此仓库管理 |
| Zed | 远程与项目开发 | 不在此仓库管理 |
| Neovim | 终端主力，本地项目/脚本 | 美观 + 实用，尽量精简 |
| Vim | 终端单文件编辑 | 零插件，只保留必要功能与熟悉键位 |
| vi / nano | 权限受限场景 | 保持系统默认 |

bash 别名与 tmux 由你单独维护；本仓库不接管 `bash/`。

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
```

需要你手动执行的系统级步骤：

```bash
sudo apt install starship yakuake
```

重启 Konsole / Yakuake / Zen，或执行 `fcitx5 -r` 让输入法皮肤生效。

首次在新机器上启动 Neovim 后：

```vim
:Lazy sync
:Lazy load nvim-treesitter
:TSInstall python lua vim vimdoc bash javascript typescript tsx html css json yaml markdown markdown_inline dart
:Mason
```

Mason 里装 README 列出的 9 个服务器。当前机器已经装好，不需要重复执行。



回滚：

```bash
./install.sh --restore ~/.dotfiles-backup-<时间戳>
```

## Neovim

目录：

```text
nvim/
├── init.lua
└── lua/
    ├── config/{options,keymaps,autocmds,lazy,lsp}.lua
    └── plugins/{colorscheme,ui,filetree,telescope,treesitter,
                 lsp,completion,git,markdown,csv}.lua
```

### 插件（19 个仓库）

- 基础：lazy.nvim、catppuccin
- 界面：lualine、bufferline、indent-blankline、dashboard-nvim、nvim-web-devicons
- 文件/搜索：nvim-tree、telescope + plenary
- 语言：nvim-treesitter（`master`，兼容 Nvim 0.11）、nvim-lspconfig、mason.nvim、mason-lspconfig
- 补全：blink.cmp（1.x）+ friendly-snippets
- Git：gitsigns.nvim
- Markdown：render-markdown.nvim
- CSV：rainbow_csv

刻意没有装：nvim-cmp 全家桶、noice/nui/notify、autopairs、colorizer、fzf-lua、fugitive、conform。Zed 已经覆盖了重型项目开发，这里不重复造一套 IDE。

### 语言支持

- Python：pyright + ruff（只做诊断，不做格式化）
- Web：ts_ls、cssls、html、jsonls、bashls
- Lua / VimScript：lua_ls、vimls
- Flutter：装了 `dart` 后可执行文件存在时自动启用 dartls；未装则保持休眠
- Markdown：treesitter + render-markdown
- CSV/TSV：rainbow_csv

LSP 由 Mason 安装。首次打开对应文件后可在 `:Mason` 里查看/补装；网络不好时按 `R` 重试，不影响编辑器启动。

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
| `<Space>mp` / `<Space>mP` | Markdown 渲染开关 / 侧边预览 |

### 外观

- Catppuccin Frappé，透明背景、圆角浮窗、`winblend=8`
- 不启用动画，`smoothscroll=false`
- 终端真正的毛玻璃来自 Konsole 的 `Opacity=0.90` + `Blur=true`；Neovim 只做透明，不做真实模糊

### 维护

- 改配置请改仓库里的文件，不要改 `~/.config/nvim` 指向的目标之外的内容；部署后它是符号链接。
- 插件升级：`:Lazy sync`，确认无误后提交 `nvim/lazy-lock.json`。
- 健康检查：`:checkhealth`、`:Mason`；treesitter 用 `:checkhealth nvim-treesitter` 或 `:TSUpdate` 查看/更新。
- 如果插件目录被中断弄脏：`:Lazy clean`，必要时删掉 `~/.local/share/nvim/lazy` 后重跑安装。

## Vim

单文件 `vim/.vimrc`，零插件：

- 保留原大配置的 UI/编辑习惯：行号、相对行号、搜索高亮、`showmatch`、`backspace`、持久撤销、`desert` 配色
- 保留你熟悉的 only_keymap 键位：`;`、`jk`、`H/L`、`Ctrl-h/j/k/l`、`Ctrl-e/y`、`Ctrl-z`、`U`、`<Space>j`、插入 `Ctrl-o` 等
- 删除 NERDTree、coc、ale、lightline、easymotion、goyo、limelight、vimtex、markdown 插件配置，以及 F4/F5/F9 和自动文件头
- 修正旧问题：`:nohls`→`:nohlsearch`、`bg18030`→`gb18030`、`noshowmode`→`showmode`、无 `+clipboard` 时不再强行设置 clipboard
- `textwidth=80` 保留给 `gq`，但去掉了自动换行（`formatoptions-=t`）
- Web/Dart/YAML 2 空格，Python/Lua/Shell/Vim 4 空格，Makefile 使用 tab

## KDE / 终端 ricing

```text
ricing/
├── kde/CatppuccinFrappeBlue.colors
├── konsole/{catppuccin-frappe-transparent.colorscheme,ning.profile}
├── fcitx5/{classicui.conf,catppuccin-frappe-blue/}
├── starship/starship.toml
└── zen/{userChrome.css,userContent.css,zen-logo-frappe.svg}
```

- **KDE**：只换全局配色，Breeze 窗口装饰、图标、光标、壁纸都不动，方便随时回退。
- **Konsole / Yakuake**：同一套 Frappé 半透明方案，Yakuake 复用 `ning.profile`。
- **Starship**：Catppuccin Powerline 预设，palette 改为 `catppuccin_frappe`；只追加带标记的初始化块到 `.bashrc`。
- **Rime/fcitx5**：只换 fcitx5 Classic UI 皮肤与候选框样式，不改 rime-ice 词库、不改 `page_size=9`。
- **Zen**：复制 userChrome/userContent 到当前 profile 的 `chrome/`，并设置 `toolkit.legacyUserProfileCustomizations.stylesheets`。
- **Zed**：保持你现有配置，不改主题与键位。

## 后续

- KWin 平铺还在选型；目前倾向先试 Karousel（单屏横向列，不会自动循环），确认后再加 `ricing/kwin/`。
- 壁纸、光标、图标、全量 KDE 全局主题暂不纳入，避免一次改太多。
- 所有 ricing 资产都放在 `ricing/`，方便以后整体替换或单独回退。
