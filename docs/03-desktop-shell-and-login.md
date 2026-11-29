# 从编辑器到登录界面：Shell、输入法、浏览器与系统外观

## Shell：为什么最后是 bash + Starship

Ricing 讨论里很容易出现一个默认答案：装 zsh、Oh My Zsh、Powerlevel10k。

但这台机器的情况是：

- 默认 shell 是 bash；
- 没有 zsh，也没有 p10k；
- 现有别名、nvm、系统脚本都在 bash 下工作；
- 目标不是“换一套 shell 生态”，而是“让现有终端更好看、更好用”。

所以最后的选择是 **保留 bash，只换提示符**。

Starship 的 Catppuccin Powerline 预设已经包含：

- 用户名/主机（可关闭）；
- 当前目录；
- git 分支与状态；
- Node/Python 版本；
- 命令耗时；
- 失败状态；
- Powerline 分隔符。

安装后只需要：

```bash
eval "$(starship init bash)"
```

### 一个版本兼容坑

预设里包含 Jujutsu（`jj`）模块。如果本机 Starship 版本较旧，会报：

```text
Error in 'StarshipRoot' at 'jj_bookmark': Unknown key
```

处理方式不是升级整个系统，而是从 `starship.toml` 里删掉不支持的 `jj_bookmark` / `jj_status` 两段。**提示符是用户级工具，不应该为了一个模块去动系统包。**

### 别名：通用与机器本地的分离

别名最后拆成两份：

- `bash/.bash_aliases`：通用的 `cd`、`git`、`tmux`、`apt`、`vi/nv` 等，可以公开；
- `bash/.bash_aliases.local`：包含本机目录、AppImage、venv、源码路径等，加入 `.gitignore`，不提交。

这是一个很小的设计，但很重要：

> **配置仓库可以公开，机器状态不必公开。**

## 终端默认英文：一个容易被忽略的交互问题

输入法默认中文时，打开终端第一件事是切换输入法。这个摩擦每天出现很多次。

处理方式分三层：

1. `~/.config/fcitx5/config` 的 `ActiveByDefault=False`；
2. `ShareInputState=Program`，让每个程序独立记忆输入状态；
3. `.bashrc` 启动时执行 `fcitx5-remote -c`，并做最多 10 次、每次 0.2 秒的重试。

为什么需要重试？因为 shell 启动时 fcitx5 可能还没完全就绪；直接执行一次可能无效。重试块只在交互式 shell 里生效，不会影响脚本。

## Rime/fcitx5：为什么候选框一直是白的

这是本轮最“反直觉”的一个问题。

已经确认：

- fcitx5 正常运行；
- Rime 是默认输入法；
- `classicui.conf` 的 `Theme=catppuccin-frappe-blue` 正确；
- 主题目录完整，`panel.svg` 是 Catppuccin 色；
- 把主题临时换成 `default-dark`，候选框**仍然是白的**。

结论：候选框不是 fcitx5 的 classicui 服务端面板，而是 **fcitx5-qt 在 Wayland 下的客户端侧候选窗**。它不读 classicui 的 `theme.conf`，所以继续改主题文件没有意义。

可选方向只有三个：

1. 换输入法前端（例如改用 fcitx5 的其他 UI 插件）；
2. 接受白色候选框；
3. 改用其他输入法框架。

这一轮选择了 **接受**：输入法的稳定性比候选框配色重要，而且白色候选框并不影响输入效率。

这件事的教训是：

> **“皮肤不生效”不一定是配置写错，也可能是这个 UI 根本不由你改的那一层绘制。**

## Zen Browser：能改 CSS，但不保证模糊

Zen 是 Flatpak 应用。主题通过 profile 的 `chrome/userChrome.css`、`userContent.css` 注入：

- 需要打开 `toolkit.legacyUserProfileCustomizations.stylesheets`；
- 需要找对当前 profile；
- 深色主题应该配合深色模式。

CSS 可以改颜色、透明度、圆角，但**不能保证窗口模糊**；模糊仍然取决于合成器和应用是否使用透明表面。

## 图标、光标、字体：统一视觉的三块拼图

最终选择：

- **图标**：Papirus-Dark；
- **光标**：Catppuccin Frappé Blue，32px；
- **UI 字体**：IBM Plex Sans 11；
- **终端字体**：Hack Nerd Font Mono 12；
- **窗口装饰**：保留 Breeze，不换成第三方 Aurorae。

为什么图标不继续用 Breeze？

- Breeze 和 KDE 融合最好，但形态偏“系统默认”；
- Papirus 的轮廓更统一，覆盖常用应用足够；
- 不需要为了图标去换整个全局主题。

为什么窗口装饰不换？

- Breeze 的标题栏和 KWin 的交互最稳；
- 第三方 Aurorae 装饰在 Wayland + 分数缩放下容易出现边角/阴影问题；
- 视觉统一可以由颜色、字体、图标完成，不必动窗口边框。

## 锁屏：一张黑底白字，点一下再输入密码

锁屏的目标很明确：

- 只显示一张黑底白字的壁纸；
- 不显示时钟、媒体控制、用户列表；
- 初始看起来像“空屏”；
- 点一下或按键后才出现密码输入。

实现分两部分：

1. **壁纸**：在 `kscreenlockerrc` 的 `[Greeter][Wallpaper][org.kde.image][General]` 里写 `Image`；
2. **隐藏 UI**：`alwaysShowClock=false`、`hideClockWhenIdle=true`、`showMediaControls=false`。

这里踩过一个 KConfig 的坑：用 `kwriteconfig6` 时把整条嵌套组写成一个带 `]` 的字符串，结果生成的是转义后的组名：

```ini
[Greeter\x5d[Wallpaper]...]
```

配置看起来写了，但 KScreenLocker 读不到。正确做法是逐级传组：

```bash
kw_nested Greeter Wallpaper org.kde.image General
```

**KConfig 的组名不是路径字符串，不能靠转义拼。**

另外要区分两个界面：

- **SDDM**：注销/重启后的登录界面；
- **KScreenLocker**：锁屏和睡眠唤醒后的界面。

它们是两个程序、两套配置。改 SDDM 不会改锁屏。

## SDDM、splash 与登录链

登录链最终是：

```text
SDDM 主题 -> 登录 -> splash -> 桌面
```

- SDDM 使用 Catppuccin Frappé Blue 主题；
- 关闭 autologin；
- splash 使用 Catppuccin 主题；
- 锁屏使用独立的黑底壁纸。

SDDM 主题需要 root 安装到 `/usr/share/sddm/themes/`，所以单独放在 `ricing/sddm/install-sddm.sh`，由用户手动执行；主 `install.sh` 不调用 `sudo`。

这是刻意的边界：

> **用户级配置自动安装；系统级配置明确交给用户。**

## 这一层的结论

- Shell 不必换生态，换提示符就能获得大部分收益；
- 别名要区分“可公开”和“机器本地”；
- 终端默认英文是一个值得修的小摩擦；
- 输入法候选框可能根本不吃 classicui 主题；
- 图标、光标、字体是低成本、高收益的统一手段；
- 锁屏和 SDDM 是两套东西；
- 系统级安装单独脚本，不污染用户级安装器。

下一篇会把整件事收束成工程方法：分层、幂等、回滚、验证，以及一组具体的踩坑记录。
