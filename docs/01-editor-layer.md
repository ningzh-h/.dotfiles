# 先划分角色，再选工具：NeoVim 与 Vim 的重构

## 起点：配置很多，但不知道哪些真的在用

最早的 Neovim 配置是一份典型的“收藏夹式配置”：

- 二十多个插件仓库；
- 从 dashboard、文件树、Telescope、LSP、补全到通知中心一应俱全；
- 一套四百多行的自定义配色；
- 很多配置块在 `init.lua` 里从没被真正加载过；
- 还有几份重复的键位文件，放在已经不再使用的目录里。

它能启动，也能编辑文件，但问题很明显：

1. **不知道自己实际用了什么**；
2. **想加一个功能时，先要绕过一堆不理解的配置**；
3. **外观很重，但真正影响开发效率的部分反而不完整**；
4. 一旦插件版本变化，排查成本比重新配置还高。

更尴尬的是：它平时主要被拿来改脚本，真正维护项目时还是回到别的编辑器。

所以这次重构的第一件事不是“换主题”，而是重新回答：**每个编辑器到底负责什么？**

## 四个编辑器，四种角色

| 工具 | 角色 | 约束 |
|---|---|---|
| Kate | 快速临时文本、短笔记、简单脚本 | 启动快，不打断当前工作 |
| Zed | 远程、项目开发、团队协作 | 已有一套熟悉的键位与插件，不在这轮重构范围 |
| NeoVim | 终端里的主力编辑器，本地个人项目/脚本 | 要实用，也要好看；但不做成另一个 VS Code |
| Vim | 终端单文件编辑 | 只保留必要功能和熟悉键位，不装插件 |

这个划分解决了一个长期矛盾：

> 不是每个场景都需要一个“全能编辑器”。

NeoVim 可以承担项目，但它不需要复制 Zed 的全部能力；Vim 可以保留肌肉记忆，但它不应该拥有插件系统。**角色清楚之后，插件就有了取舍标准。**

## NeoVim：把“能装”变成“该装”

重构后的 Neovim 保留了 22 个插件仓库，数量不算极少，但每一项都有明确职责：

- **基础设施**：lazy.nvim、nvim-web-devicons；
- **外观**：Catppuccin、lualine、bufferline、indent-blankline、dashboard；
- **导航**：Telescope + plenary、nvim-tree；
- **语言**：nvim-treesitter、nvim-lspconfig、mason.nvim、mason-lspconfig；
- **补全**：blink.cmp + friendly-snippets；
- **编辑辅助**：gitsigns、nvim-autopairs、rainbow-delimiters、nvim-surround；
- **文档/数据**：render-markdown、rainbow_csv。

同时明确删掉了：

- nvim-cmp 及其六个依赖（由 blink.cmp 替代）；
- noice / nui / nvim-notify（通知链太重）；
- fzf-lua（外部 `fzf` 二进制缺失，Telescope + `fdfind` 已经足够）；
- fugitive（保留更轻的 gitsigns）；
- vim-markdown / markdown-preview（改用 buffer 内渲染）；
- 自动格式化与 format-on-save（这一轮明确不做）；
- 重复的 LSP 文件和旧键位副本。

### 语言支持：按“真的会写”来装

LSP 服务器只保留：

```text
pyright, ruff, lua_ls, ts_ls, cssls,
html, jsonls, bashls, vimls
```

`ruff` 只做诊断，不做格式化；`dartls` 只有在 `dart` 可执行文件存在时才启用，所以没有 Flutter SDK 的机器上不会报错，装上 SDK 后会自动接上。

Treesitter 解析器同样是按需列表：Python、Lua、Vim、Vimdoc、Bash、JavaScript、TypeScript、TSX、HTML、CSS、JSON、YAML、Markdown、Markdown_inline、Dart。CSV 不靠 Treesitter，交给 rainbow_csv。

这不是“支持的语言越多越好”，而是：**配置里出现的每一项，都要能指到一个具体的使用场景。**

### 为什么不做格式化

格式化看起来是“顺手加上”的功能，但它会引入一整套额外决策：

- 用哪个 formatter；
- 什么时候触发；
- 保存时是否阻塞；
- 和 LSP 的 format 能力如何 fallback；
- 团队项目里是否应该覆盖项目自己的配置。

这一轮的目标是“终端里能正常开发”，不是“把编辑器变成 CI”。所以格式化被明确排除，保留 LSP 的诊断、跳转、重命名和补全即可。Markdown 预览是例外，因为它直接改善阅读体验，而且不需要改动源文件。

### 键位：把肌肉记忆放在插件前面

键位设计的原则是：**先保持跨编辑器的肌肉记忆，再给插件分配新键。**

保留下来的习惯包括：

- `Space` 作为 leader；
- `;` 映射为 `:`；
- `jk` 退出插入模式；
- `H` / `L` 跳到行首/行尾；
- `Ctrl-h/j/k/l` 在窗口间移动；
- 插入模式里 `Ctrl-h/j/k/l` 作为方向键；
- `U` 重做，`Ctrl-z` 全选；
- `Meta` 不参与编辑器内部键位。

插件键位统一收在 leader 下：

```text
<leader>e          文件树
<leader>ff/fg/fb   找文件 / 实时搜索 / 缓冲区
<leader>fr/fh/fd   最近文件 / 帮助 / 诊断
<leader>bd/bn/bp   关闭 / 下一个 / 上一个缓冲区
<leader>?          快捷键速查浮窗
<leader>mp/mP      Markdown 渲染 / 侧边预览
```

这样即使换到 Vim，核心移动和编辑手感仍然一致；只有插件能力是 Neovim 独有的。

### 版本坑：三个必须记住的版本约束

这次重构踩到的坑，几乎都和“默认分支不是给当前 Neovim 用的”有关：

1. **nvim-treesitter**
   - `main` 是重写版，要求 Neovim 0.12 nightly；
   - 当前稳定版是 0.11.x，必须用 `branch = "master"`；
   - 否则 `:TSInstall` 没有输出，解析器也编不出来。

2. **blink.cmp**
   - 默认分支是 v2，要求 Neovim 0.12；
   - 稳定版必须显式 `version = "1.*"`，否则启动会提示版本不满足。

3. **lazy.nvim 的锁文件**
   - 网络不稳定时，插件目录可能只建了一半；
   - `lazy-lock.json` 可能被写成只有 `{` 的损坏文件；
   - 正确做法是先清理半成品目录，再重新 `Lazy! install`，不要硬修锁文件。

还有一个测试细节：用 `nvim -u init.lua` 启动时，`nvim/lua` 不会自动进入 `runtimepath`，会报 `module 'config.options' not found`。这不是配置坏了，而是测试命令少了：

```bash
nvim --headless \
  --cmd 'set runtimepath^=$HOME/.dotfiles/nvim' \
  -u "$HOME/.dotfiles/nvim/init.lua" \
  +'lua print("OK")' +qa!
```

## Vim：不装插件，但要有手感

Vim 的目标不是“轻量版 Neovim”，而是**终端单文件编辑的稳定底座**。

最终只保留一个 `.vimrc`，大约两百多行，零插件。它包含：

- 和大配置一致的 UI：行号、相对行号、光标行、搜索高亮、显示模式；
- 必要的编辑设置：`backspace`、`hidden`、`autoread`、持久撤销；
- 与 Neovim 一致的键位：`;`、`jk`、`H/L`、窗口移动、插入模式方向键、可视模式缩进；
- 原生功能：`matchparen`、`showmatch`、`TODO/FIXME` 高亮、插入/退出时切换相对行号；
- 文件类型缩进：Web/Dart/JSON/YAML 两空格，Python/Lua/Shell/Vim 四空格，Makefile 用 Tab；
- 一套 Catppuccin Frappé 配色，通过仓库内的 colorscheme 文件加载。

同时修掉了原配置里的几个小问题：

- `:nohls` 不是合法命令，改成 `:nohlsearch`；
- `bg18030` 是笔误，改成 `gb18030`；
- `noshowmode` 在没有 lightline 的情况下会让模式提示消失，改为 `showmode`；
- `textwidth=80` 保留给 `gq`，但 `formatoptions-=t` 关闭自动换行；
- 系统 Vim 没有 `+clipboard`，所以不再假设系统剪贴板可用。

Vim 不追求“看起来像 IDE”。它只需要在你打开一个配置文件、一个临时脚本、一个 `/etc` 下的文本时，**立刻可用、键位熟悉、不添乱**。

## 这一层的结论

- 工具角色比工具数量重要；
- 插件数量不是配置质量；
- 每个插件都应该能回答“没有它，具体哪一步会变慢”；
- 版本约束要写进配置，不要靠记忆；
- 键位是跨编辑器的资产，插件只是临时工具；
- Vim 的“少”不是妥协，是设计。

下一篇会把视线从编辑器移到终端和窗口管理器：同样是“透明”，为什么有的地方是真玻璃，有的地方只是一层半透明颜色。
