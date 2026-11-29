# Ricing 的工程化：分层、回滚与踩坑记录

## Ricing 到最后，都是工程问题

当配置从“一个 `.vimrc`”变成“编辑器 + 终端 + 窗口管理器 + 输入法 + 浏览器 + 登录界面”时，问题就不再是“这个值写多少”，而是：

- 改错了怎么回滚；
- 换机器怎么复现；
- 哪些步骤需要 `sudo`；
- 哪些步骤可以重复执行；
- 怎么知道“已经生效”而不是“看起来像生效”。

这套仓库的结构，就是围绕这些问题长出来的。

## 目录结构：按“层”而不是按“应用”堆

```text
~/.dotfiles/
├── nvim/                  # NeoVim
├── vim/                   # Vim
├── bash/                  # Shell 别名
├── tmux/                  # 已完成的 tmux
├── ricing/
│   ├── kde/               # 配色、面板、Dock、KWin 规则、splash
│   ├── konsole/           # 终端颜色方案与 profile
│   ├── kvantum/           # Qt 主题
│   ├── kwin/              # Karousel 与快捷键脚本
│   ├── fcitx5/            # 输入法主题与配置
│   ├── starship/          # 提示符
│   ├── zen/               # 浏览器 CSS
│   ├── sddm/              # 登录主题（需要 sudo）
│   └── TROUBLESHOOTING.md # 踩坑与当前值
├── docs/                  # 这组文章
├── install.sh             # 用户级安装
└── README.md              # 入口
```

原则：

1. **用户级配置**由 `install.sh` 自动完成；
2. **系统级配置**（SDDM、`/usr/share`）放在独立脚本，明确要求用户执行；
3. **每个主题/配置都保留来源、版本、许可**；
4. **个人壁纸、账号、聊天记录、私有路径不入库**。

## 幂等：脚本要能跑第二次

所有脚本都尽量满足：

- 目标已存在时，不重复创建；
- 已有配置先备份，再写入；
- 不删除用户数据；
- 修改 KConfig 时保留其它键；
- 支持 `--dry-run`；
- 失败时明确告诉用户哪一步没做，而不是静默跳过。

例如安装器里每个模块都有一个开关：

```text
--no-kde
--no-konsole
--no-yakuake
--no-rime
--no-zen
--no-karousel
--no-tiledmenu
--no-modern
```

这不是为了“选项多”，而是为了**故障隔离**：当只有一个模块出问题时，不必重跑全部。

## 回滚：备份目录是最后一道保险

每次安装/修改前，脚本会创建：

```text
~/.dotfiles-backup-<timestamp>/
```

备份可能包括：

- `kglobalshortcutsrc`；
- `kwinrulesrc`；
- `konsolerc`；
- `plasmashellrc`；
- `kscreenlockerrc`；
- `/etc/sddm.conf`；
- 现有主题目录。

`install.sh --restore` 会移除已部署的符号链接并恢复备份。**先能回滚，再谈美化。**

## 验证：不要用“看起来对”当验收

这一轮实际用过的验证方式：

- `bash -n` 检查所有脚本；
- `nvim --headless` 启动并打印 `NVIM_OK`；
- `vim -Nu .vimrc -es -c 'qa!'` 退出码；
- `:checkhealth` 检查 lazy/LSP/Treesitter；
- 打开真实 `.py/.ts/.lua/.sh/.vim` 文件看 LSP attach；
- `:TSInstall` 后检查 parser 文件；
- KGlobalAccel 查询每个快捷键的 owner；
- `kreadconfig6` 读取实际生效值；
- `desktop-file-validate` 检查 autostart；
- `spectacle` 截图确认视觉效果；
- 计时启动，避免“功能全但启动 2 秒”。

**测试命令本身也可能是错的。** 比如：

```bash
nvim --headless +'Lazy! load nvim-autopairs' -l script.lua
```

会报 `E492: 不是编辑器的命令`，因为命令执行时 lazy.nvim 还没初始化。这不是插件坏了，是测试时机不对。正确方式是打开真实文件触发事件，或在启动后调用 `require("lazy").load()`。

## 踩坑记录

| 现象 | 根因 | 解决 |
|---|---|---|
| `:TSInstall` 无输出 / 解析器编不出来 | nvim-treesitter 默认 `main` 要求 Neovim 0.12 | 显式 `branch = "master"`，适配 0.11 |
| `blink.cmp v2 requires nvim 0.12+` | 默认分支是 v2 | 固定 `version = "1.*"` |
| `lazy-lock.json` 只有 `{` | 网络中断留下半成品插件目录 | 清理 `.cloning`/空目录，重新 `Lazy! install` |
| `module 'config.options' not found` | `nvim -u` 不自动加 `nvim/lua` 到 rtp | 测试时 `--cmd 'set runtimepath^=...'` |
| Konsole 背景图不显示 | `Wallpaper` 写了 `file://` | 改绝对路径 |
| Kvantum 调透明度没反应 | Wayland/Qt6/150% 缩放下整窗透明不生效 | 用 KWin Window Rule |
| KWin 规则不生效 | 缺少 `*rule=2` / `wmclassmatch=2` | 补字段后 `reconfigure` |
| 锁屏还是默认界面 | KConfig 组名被转义 | 逐级 `--group`，不要拼路径字符串 |
| Rime 候选框一直是白的 | fcitx5-qt 客户端侧面板，不吃 classicui 主题 | 接受，或换输入法前端 |
| 终端启动还是中文 | `ActiveByDefault` + 输入状态未重置 | `ActiveByDefault=False` + `fcitx5-remote -c` 重试 |
| Quicklaunch 图标拖不动 | 普通模式不能编辑 | 进入 Plasma 编辑模式或用 Edit Launchers |
| SDDM 改了但锁屏没变 | SDDM 和 KScreenLocker 是两套程序 | 分别配置 |
| 睡眠唤醒仍默认 | 改的是 SDDM，不是锁屏 | 改 `kscreenlockerrc` |
| 新终端没有透明 | 旧窗口不会自动换 profile | 开新窗口/重启 Yakuake |

## 隐私：公开仓库里不应该有什么

- 用户名、主机名、GitHub 账号、邮箱；
- 聊天软件账号、token、API key；
- 内网 IP、代理账号密码；
- 私有壁纸、个人照片、收藏路径；
- 带个人目录的 `.local` 别名；
- 钱包、密钥、浏览器 profile。

通用别名可以公开；带本机路径的别名放 `.bash_aliases.local` 并忽略。文章里的路径统一用 `~` 或 `$HOME`，不写真实用户名。

## 最后：什么样的 Ricing 算“完成”

不是“截图看起来像某个桌面”，而是：

- 重启后仍然一致；
- 新窗口/新应用也能得到同样的材质；
- 改错能回滚；
- 换机器能按文档复现；
- 启动速度没有被美观拖垮；
- 每天使用时，不需要想起“这个配置是怎么来的”。

**好看是结果，不是方法。** 方法是分层、可重复、可回滚、可验证。

这套配置还会继续改。下一次改的时候，希望这几篇文章能让人先想起“问题在哪一层”，而不是先打开一个 400 行的主题文件。
