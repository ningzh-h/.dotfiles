# Karousel（KWin 滚动平铺）

- 上游：https://github.com/peterfajdiga/karousel
- 版本：0.18，构建自 upstream commit `baeff39`（2026-10-25）
- 许可证：GPLv3，见 `karousel/LICENSE`
- 本目录只放构建好的 KWin 脚本包，不含 TypeScript 源码。

## 依赖

```bash
sudo apt install qml6-module-org-kde-notifications
```

Karousel 还依赖 QtQuick 6、`org.kde.kwin` QML 模块；Ubuntu 26.04 / Plasma 6.6 已满足。

## 安装

```bash
./install.sh          # 默认会安装 Karousel
# 或只装 KWin 部分：
./install.sh --no-kde --no-konsole --no-yakuake --no-rime --no-zen --no-starship
```

安装脚本会：

1. 用 `kpackagetool6 --type=KWin/Script` 安装/升级 `karousel/package`
2. 写入 `kwinrc` 的 `[Plugins] karouselEnabled=true`
3. 把 `[Script-karousel]` 的 `gapsOuterTop/Bottom/Left/Right` 设为 `0`（窗口之间仍有 8px）
4. 提示你重启 KWin 或注销

缺少 QML 模块时脚本会跳过，不会把 KWin 弄坏。卸载：

```bash
kpackagetool6 --type=KWin/Script --remove=karousel
```

## 行为

- 单屏横向滚动，窗口保持用户设定宽度，不会自动最大化。
- 没有工作区？有：KDE 每个虚拟桌面/activity 各自一套网格。但**不支持**窗口显示在所有桌面、多 activities，也**不支持多屏**。
- 滚到头不会循环，会在边缘停住；用 `Meta+Home/End` 跳到首/末列。

日常操作（含新窗口变窄、数字键、多桌面、配置项）见 [CHEATSHEET.md](CHEATSHEET.md)。

## 常用默认键

| 快捷键 | 作用 |
| --- | --- |
| `Meta+Space` | 切换浮动 |
| `Meta+A` / `Meta+D` | 焦点左 / 右 |
| `Meta+W` / `Meta+S` | 焦点上 / 下 |
| `Meta+Shift+A/D/W/S` | 移动窗口 |
| `Meta+Home` / `Meta+End` | 跳到首 / 末列 |
| `Meta+Alt+Home/End` | 滚动到首 / 末列 |
| `Meta+X` | 当前列堆叠 |
| `Meta+R` / `Meta+Shift+R` | 循环预设列宽 |
| `Meta+Ctrl++` / `Meta+Ctrl+-` | 增 / 减列宽 |
| `Meta+Alt+Return` | 居中当前窗口 |

`Meta+D/W/S`、`Meta+Ctrl+A/D` 等会和 KDE 默认快捷键冲突；装好后到“系统设置 → 快捷键 → KWin”里按自己习惯重绑，不必全用默认。

## 备注

- 之前也评估过 Polonium（动态平铺）和 Krohnkite（仓库已不可用）；当前选 Karousel 是因为单屏滚动 + 简单的列模型更适合这台 2560x1600。
- 如果以后换 Niri/Hyprland，只需替换 `ricing/kde/` 和 `ricing/kwin/`，其他 ricing 与编辑器配置可继续复用。
