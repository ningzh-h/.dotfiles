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
- 滚到头不会循环，会在边缘停住；用 `Meta+Alt+,` / `Meta+Alt+.` 跳到首/末列。

日常操作（含新窗口变窄、浮动、配置项）见 [CHEATSHEET.md](CHEATSHEET.md)。

## 常用键（已重绑）

| 快捷键 | 作用 |
| --- | --- |
| `Meta+Ctrl+H/L` | 焦点左 / 右 |
| `Meta+Ctrl+K/J` | 焦点上 / 下 |
| `Meta+Shift+H/L/K/J` | 移动窗口 |
| `Meta+Alt+H/L` | 移动整列 |
| `Meta+Alt+,` / `.` | 跳到最左 / 最右列 |
| `Meta+Alt+A/D` | 向左 / 右滚动一列 |
| `Meta+Alt+=` / `-` | 当前列加宽 / 变窄 |
| `Meta+Space` | 浮动 / 平铺当前窗口 |

已移除：数字跳列、预设宽度循环/最大/最小、堆叠、挤列、居中、屏幕切换；列宽只保留 `Meta+Alt+=/-`。原因见 [CHEATSHEET.md](CHEATSHEET.md)：没有列编号提示，数字跳列不直观。

KDE 默认的 `Meta+A/D/W/S`、`Meta+数字`、`Meta+R`、`Meta+Home/End` 仍然归 KDE。`Meta+Alt+L` 与 KDE 键盘布局切换冲突，但本机只有 `us` 布局；脚本会备份配置后解绑该 KDE 快捷键，把 L 让给“移动列”。重绑脚本是 `karousel-shortcuts.sh`，可重复运行。

## 踩坑记录

- 依赖是 `qml6-module-org-kde-notifications`（Qt6），不是旧的 `qml-module-org-kde-notifications`；装错会加载失败。
- 默认 `gapsOuter*=16`，两侧会有很宽的边；要 0 需写 `[Script-karousel]` 并重载/注销，`install.sh` 已处理。
- KDE 默认快捷键抢走 `Meta+A/D/W/S`、`Meta+数字`、`Meta+R`、`Meta+Home/End`；用 `karousel-shortcuts.sh` 重绑，改完要重载 KWin/KGlobalAccel。
- `Meta+Alt+L` 原本是 KDE “切换上次键盘布局”；本机只有 `us` 布局，脚本备份后解绑，把 L 让给“移动列”。多布局用户改别的键。
- 滚到头不会循环，会在边缘停住；用首/末列键跳。
- 新 Konsole 变窄是列模型，不是 bug；用 `Meta+Alt+=/-`、鼠标拖或 window rule。
- 完整记录：[`../TROUBLESHOOTING.md`](../TROUBLESHOOTING.md)。

## 备注

- 之前也评估过 Polonium（动态平铺）和 Krohnkite（仓库已不可用）；当前选 Karousel 是因为单屏滚动 + 简单的列模型更适合这台 2560x1600。
- 如果以后换 Niri/Hyprland，只需替换 `ricing/kde/` 和 `ricing/kwin/`，其他 ricing 与编辑器配置可继续复用。
