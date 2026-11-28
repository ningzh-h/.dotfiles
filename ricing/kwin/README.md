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
4. 用 `karousel-shortcuts.sh` 重绑一套避开 KDE 默认快捷键的键位
5. 提示你重启 KWin 或注销

缺少 QML 模块时脚本会跳过，不会把 KWin 弄坏。卸载：

```bash
kpackagetool6 --type=KWin/Script --remove=karousel
```

## 行为

- 单屏横向滚动，窗口保持用户设定宽度，不会自动最大化。
- 没有工作区？有：KDE 每个虚拟桌面/activity 各自一套网格。但**不支持**窗口显示在所有桌面、多 activities，也**不支持多屏**。
- 滚到头不会循环，会在边缘停住；用 `Meta+Alt+,` / `Meta+Alt+.` 跳到首/末列，或 `Meta+Alt+1..9` 直接跳列。

日常操作（含新窗口变窄、数字键、多桌面、配置项）见 [CHEATSHEET.md](CHEATSHEET.md)。

## 常用键（已重绑）

| 快捷键 | 作用 |
| --- | --- |
| `Meta+Ctrl+H/L` | 焦点左 / 右 |
| `Meta+Ctrl+K/J` | 焦点上 / 下 |
| `Meta+Shift+H/L/K/J` | 移动窗口 |
| `Meta+Alt+Shift+H/L` | 移动整列 |
| `Meta+Alt+1..9` | 跳到第 N 列 |
| `Meta+Alt+Shift+1..9` | 把当前列移到第 N 位 |
| `Meta+Alt+Shift+R/E` | 循环 / 反向循环预设列宽 |
| `Meta+Ctrl++/-` | 增 / 减列宽 |
| `Meta+Alt+X` | 当前列堆叠 |
| `Meta+Alt+A/D` | 向左 / 右滚动一列 |
| `Meta+Alt+PgUp/PgDn` | 连续滚动 |
| `Meta+Alt+Return` | 居中当前窗口 |
| `Meta+Space` | 浮动 / 平铺当前窗口 |

KDE 默认的 `Meta+A/D/W/S`、`Meta+数字`、`Meta+R`、`Meta+Home/End` 仍然归 KDE，所以 Karousel 不再使用它们。重绑脚本是 `karousel-shortcuts.sh`，可重复运行；完整表见 [CHEATSHEET.md](CHEATSHEET.md)。

## 备注

- 之前也评估过 Polonium（动态平铺）和 Krohnkite（仓库已不可用）；当前选 Karousel 是因为单屏滚动 + 简单的列模型更适合这台 2560x1600。
- 如果以后换 Niri/Hyprland，只需替换 `ricing/kde/` 和 `ricing/kwin/`，其他 ricing 与编辑器配置可继续复用。
