#!/usr/bin/env bash
# 只做用户级安装：不调用 sudo，不重启任何图形程序。
# 用法：./install.sh [--dry-run] [--restore <backup>] [--no-kde] [--no-konsole]
#                    [--no-yakuake] [--no-rime] [--no-zen] [--no-starship] [--no-karousel]
#                    [--no-panel] [--no-kvantum] [--no-tiledmenu] [--no-modern]
#                    [--no-dolphin-opacity]
set -euo pipefail

REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0
RESTORE_DIR=""
DO_KDE=1
DO_KONSOLE=1
DO_YAKUAKE=1
DO_RIME=1
DO_ZEN=1
DO_STARSHIP=1
DO_KAROUSEL=1
DO_PANEL=1
DO_KVANTUM=1
DO_TILEDMENU=1
DO_MODERN=1
DO_DOLPHIN_OPACITY=1
BACKUP_ROOT=""

usage() {
  sed -n '2,4p' "$0" | sed 's/^# \{0,1\}//'
}

say() {
  printf '%s\n' "$*"
}

run() {
  if ((DRY_RUN)); then
    printf '[dry-run]'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

ensure_backup_root() {
  if [[ -z $BACKUP_ROOT ]]; then
    BACKUP_ROOT="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
  fi
}

# 把目标移动进备份，适合会被我们替换成符号链接的目标。
backup_target() {
  local target="$1"
  [[ -e $target || -L $target ]] || return 0
  ensure_backup_root
  local rel="${target#"$HOME"/}"
  local dest="$BACKUP_ROOT/files/$rel"
  if ((DRY_RUN)); then
    say "[dry-run] 备份 $target -> $dest"
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  mv "$target" "$dest"
}

# 只复制备份，保留原文件；适合 .bashrc、user.js 这种需要追加内容的文件。
backup_copy() {
  local target="$1"
  [[ -e $target ]] || return 0
  ensure_backup_root
  local rel="${target#"$HOME"/}"
  local dest="$BACKUP_ROOT/files/$rel"
  if ((DRY_RUN)); then
    say "[dry-run] 复制备份 $target -> $dest"
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  cp -a "$target" "$dest"
}

link_target() {
  local src="$1" dst="$2"
  local abs
  abs="$(readlink -f -- "$src")"
  if [[ -L $dst ]] && [[ "$(readlink -f -- "$dst" 2>/dev/null || true)" == "$abs" ]]; then
    say "已链接：$dst"
    return 0
  fi
  backup_target "$dst"
  run mkdir -p "$(dirname "$dst")"
  run ln -s "$abs" "$dst"
  say "链接：$dst -> $abs"
}

copy_asset() {
  local src="$1" dst="$2"
  if [[ -f $src && -f $dst ]] && cmp -s "$src" "$dst"; then
    say "未变化：$dst"
    return 0
  fi
  if [[ -d $src && -d $dst ]] && diff -qr "$src" "$dst" >/dev/null 2>&1; then
    say "未变化：$dst"
    return 0
  fi
  backup_target "$dst"
  run mkdir -p "$(dirname "$dst")"
  run cp -a "$src" "$dst"
  say "安装：$dst"
}

kwrite() {
  if command -v kwriteconfig6 >/dev/null 2>&1; then
    run kwriteconfig6 "$@" || say "警告：kwriteconfig6 失败（可稍后在系统设置里手动设置）"
  else
    say "找不到 kwriteconfig6，跳过配置写入。"
  fi
}

restore_backup() {
  local backup="$1"
  if [[ ! -d "$backup/files" ]]; then
    say "不是有效的备份目录：$backup"
    exit 1
  fi
  say "从 $backup 恢复..."
  local src dst rel
  # 递归找到备份里的每一个路径；如果当前目标已经变成我们创建的符号链接，
  # 先移除它，避免 cp 把原来的真实目录写进链接目标。
  while IFS= read -r -d '' src; do
    rel="${src#"$backup/files"/}"
    dst="$HOME/$rel"
    if [[ -L $dst ]]; then
      run rm -f "$dst"
    fi
  done < <(find "$backup/files" -mindepth 1 -print0)
  run cp -a "$backup/files/." "$HOME/"
  say "恢复完成。部分正在运行的程序需要你自己重启。"
}

while (($#)); do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --restore)
      [[ $# -ge 2 ]] || { say "--restore 需要备份目录"; exit 1; }
      RESTORE_DIR="$2"
      shift
      ;;
    --no-kde) DO_KDE=0 ;;
    --no-konsole) DO_KONSOLE=0 ;;
    --no-yakuake) DO_YAKUAKE=0 ;;
    --no-rime) DO_RIME=0 ;;
    --no-zen) DO_ZEN=0 ;;
    --no-starship) DO_STARSHIP=0 ;;
    --no-karousel) DO_KAROUSEL=0 ;;
    --no-panel) DO_PANEL=0 ;;
    --no-kvantum) DO_KVANTUM=0 ;;
    --no-tiledmenu) DO_TILEDMENU=0 ;;
    --no-modern) DO_MODERN=0 ;;
    --no-dolphin-opacity) DO_DOLPHIN_OPACITY=0 ;;
    -h|--help) usage; exit 0 ;;
    *) say "未知参数：$1"; usage; exit 1 ;;
  esac
  shift
done

if [[ -n $RESTORE_DIR ]]; then
  restore_backup "$RESTORE_DIR"
  exit 0
fi

say "仓库：$REPO_ROOT"
((DRY_RUN)) && say "模式：dry-run（只打印，不修改）"

# --- 基础编辑器 -------------------------------------------------------------
link_target "$REPO_ROOT/nvim" "$HOME/.config/nvim"
link_target "$REPO_ROOT/vim/.vimrc" "$HOME/.vimrc"

# --- Starship ---------------------------------------------------------------
if ((DO_STARSHIP)); then
  link_target "$REPO_ROOT/ricing/starship/starship.toml" "$HOME/.config/starship.toml"
  if command -v starship >/dev/null 2>&1; then
    bashrc="$HOME/.bashrc"
    marker="# >>> dotfiles starship >>>"
    if grep -qF "$marker" "$bashrc" 2>/dev/null; then
      say "Starship 已在 .bashrc 中初始化。"
    else
      backup_copy "$bashrc"
      if ((DRY_RUN)); then
        say "[dry-run] 向 $bashrc 追加 Starship 初始化块"
      else
        {
          printf '\n%s\n' "$marker"
          printf '%s\n' 'eval "$(starship init bash)"'
          printf '%s\n' '# <<< dotfiles starship <<<'
        } >>"$bashrc"
        say "已向 .bashrc 追加 Starship 初始化。"
      fi
    fi
  else
    say "未安装 starship，跳过 shell 提示符；先运行：sudo apt install starship"
  fi
fi

# --- 终端默认英文输入 -------------------------------------------------------
# fcitx5 的 ActiveByDefault 是全局的；Konsole/Yakuake 的 shell 启动时单独关掉中文，
# 这样浏览器/聊天仍可保持中文默认，终端里按 Ctrl+Space 再切中文。
if ((DO_RIME)); then
  copy_asset "$REPO_ROOT/ricing/fcitx5/autostart/fcitx5-classicui.desktop" \
    "$HOME/.config/autostart/fcitx5-classicui.desktop"
  bashrc="$HOME/.bashrc"
  marker="# >>> dotfiles terminal input english >>>"
  if grep -qF "$marker" "$bashrc" 2>/dev/null; then
    say "终端英文输入块已存在。"
  else
    backup_copy "$bashrc"
    if ((DRY_RUN)); then
      say "[dry-run] 向 $bashrc 追加终端英文输入块"
    else
      {
        printf '\n%s\n' "$marker"
        printf '%s\n' 'if command -v fcitx5-remote >/dev/null 2>&1; then'
        printf '%s\n' '  for _ in 1 2 3 4 5 6 7 8 9 10; do'
        printf '%s\n' '    fcitx5-remote -c >/dev/null 2>&1 && break'
        printf '%s\n' '    sleep 0.2'
        printf '%s\n' '  done'
        printf '%s\n' 'fi'
        printf '%s\n' '# <<< dotfiles terminal input english <<<'
      } >>"$bashrc"
      say "已追加：新 shell 默认关闭 fcitx5 中文输入。"
    fi
  fi
fi

# --- KDE 全局配色 -----------------------------------------------------------
if ((DO_KDE)); then
  copy_asset "$REPO_ROOT/ricing/kde/CatppuccinFrappeBlue.colors" \
    "$HOME/.local/share/color-schemes/CatppuccinFrappeBlue.colors"
  backup_copy "$HOME/.config/kdeglobals"
  if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
    if ! run plasma-apply-colorscheme CatppuccinFrappeBlue; then
      say "plasma-apply-colorscheme 失败，改用 kwriteconfig6 写入。"
      kwrite --file "$HOME/.config/kdeglobals" --group General --key ColorScheme CatppuccinFrappeBlue
    fi
  else
    kwrite --file "$HOME/.config/kdeglobals" --group General --key ColorScheme CatppuccinFrappeBlue
  fi
  say "KDE 配色已设置为 Catppuccin Frappe Blue（Breeze 窗口装饰/图标保持不变）。"

  if ((DO_PANEL)); then
    backup_copy "$HOME/.config/plasmashellrc"
    if [[ -f $HOME/.config/plasmashellrc ]]; then
      if ((DRY_RUN)); then
        python3 "$REPO_ROOT/ricing/kde/apply-panel-dock.py" --dry-run >/dev/null
      else
        python3 "$REPO_ROOT/ricing/kde/apply-panel-dock.py"
      fi
      say "底栏已写入 Dock 快照：悬浮/居中/Fit content/Auto Hide/Translucent（厚度保持 54）。"
    else
      say "找不到 ~/.config/plasmashellrc，跳过底栏设置。"
    fi
  fi
fi

# --- Tiled Menu（Plasma 弹窗启动器，可选） ---------------------------------
if ((DO_TILEDMENU)); then
  tm_pkg="$REPO_ROOT/ricing/kde/tiledmenu/package"
  if [[ ! -d $tm_pkg ]]; then
    say "未找到 Tiled Menu 包，跳过。"
  elif ! command -v kpackagetool6 >/dev/null 2>&1; then
    say "找不到 kpackagetool6，跳过 Tiled Menu。"
  else
    if ! run kpackagetool6 --type Plasma/Applet --upgrade="$tm_pkg"; then
      run kpackagetool6 --type Plasma/Applet --install="$tm_pkg"
    fi
    say "Tiled Menu 已安装；在面板编辑模式里用它替换 Kickoff（Meta 绑定沿用 launchermenu）。"
  fi
fi

# --- Kvantum（Qt 应用玻璃） -------------------------------------------------
if ((DO_KVANTUM)); then
  if ! command -v kvantummanager >/dev/null 2>&1; then
    say "未安装 Kvantum；Qt 应用玻璃暂不启用。安装后重跑本脚本："
    say "  sudo apt install qt-style-kvantum qt-style-kvantum-themes"
  else
    mkdir -p "$HOME/.config/Kvantum"
    run cp -a "$REPO_ROOT/ricing/kvantum/catppuccin-frappe-blue" "$HOME/.config/Kvantum/"
    backup_copy "$HOME/.config/Kvantum/kvantum.kvconfig"
    backup_copy "$HOME/.config/kdeglobals"
    kwrite --file "$HOME/.config/Kvantum/kvantum.kvconfig" --group General --key theme catppuccin-frappe-blue
    kwrite --file "$HOME/.config/kdeglobals" --group General --key widgetStyle kvantum
    say "Kvantum 主题已设为 catppuccin-frappe-blue；注销/重登后 Qt 应用生效。"
    say "撤销：kwriteconfig6 --file ~/.config/kdeglobals --group General --key widgetStyle Breeze"
  fi
fi

# --- Karousel（KWin 滚动平铺） ---------------------------------------------
if ((DO_KAROUSEL)); then
  karousel_pkg="$REPO_ROOT/ricing/kwin/karousel/package"
  if [[ ! -d $karousel_pkg ]]; then
    say "未找到 Karousel 包，跳过。"
  elif ! command -v kpackagetool6 >/dev/null 2>&1; then
    say "找不到 kpackagetool6，跳过 Karousel。"
  elif ! dpkg -s qml6-module-org-kde-notifications >/dev/null 2>&1; then
    say "Karousel 需要 qml6-module-org-kde-notifications；请先运行："
    say "  sudo apt install qml6-module-org-kde-notifications"
    say "安装后重跑本脚本即可。"
  else
    backup_copy "$HOME/.config/kwinrc"
    if ! run kpackagetool6 --type=KWin/Script --upgrade="$karousel_pkg"; then
      run kpackagetool6 --type=KWin/Script --install="$karousel_pkg"
    fi
    kwrite --file "$HOME/.config/kwinrc" --group Plugins --key karouselEnabled true
    # 屏幕四边不留缝，窗口之间仍由 gapsInner 留出间隔。
    for gap in gapsOuterTop gapsOuterBottom gapsOuterLeft gapsOuterRight; do
      kwrite --file "$HOME/.config/kwinrc" --group "Script-karousel" --key "$gap" 0
    done
    backup_copy "$HOME/.config/kglobalshortcutsrc"
    if command -v dbus-send >/dev/null 2>&1; then
      if ((DRY_RUN)); then
        "$REPO_ROOT/ricing/kwin/karousel-shortcuts.sh" --dry-run || true
      else
        "$REPO_ROOT/ricing/kwin/karousel-shortcuts.sh" || \
          say "快捷键重绑未完全成功；登录后可在仓库里手动运行 ricing/kwin/karousel-shortcuts.sh"
      fi
    else
      say "找不到 dbus-send，跳过 Karousel 快捷键重绑。"
    fi
    say "Karousel 已安装并启用（外侧 gap=0，快捷键已避开 KDE 默认）；重启 KWin 或注销后生效。"
  fi
fi

# --- Konsole ---------------------------------------------------------------
if ((DO_KONSOLE)); then
  copy_asset "$REPO_ROOT/ricing/konsole/catppuccin-frappe-transparent.colorscheme" \
    "$HOME/.local/share/konsole/catppuccin-frappe-transparent.colorscheme"
  copy_asset "$REPO_ROOT/ricing/konsole/catppuccin-frappe-terminal.colorscheme" \
    "$HOME/.local/share/konsole/catppuccin-frappe-terminal.colorscheme"
  copy_asset "$REPO_ROOT/ricing/konsole/ning.profile" \
    "$HOME/.local/share/konsole/ning.profile"
  backup_copy "$HOME/.config/konsolerc"
  kwrite --file "$HOME/.config/konsolerc" --group "Desktop Entry" --key DefaultProfile "ning.profile"
  say "Konsole 已安装透明 Frappé 方案与 ning 配置；新开窗口生效。"
fi

# --- Yakuake（可选，未安装就跳过） ------------------------------------------
if ((DO_YAKUAKE)); then
  if command -v yakuake >/dev/null 2>&1; then
    backup_copy "$HOME/.config/yakuakerc"
    kwrite --file "$HOME/.config/yakuakerc" --group "Desktop Entry" --key DefaultProfile "ning.profile"
    autostart="$HOME/.config/autostart"
    run mkdir -p "$autostart"
    copy_asset "$REPO_ROOT/ricing/yakuake/org.kde.yakuake.desktop" \
      "$autostart/org.kde.yakuake.desktop"
    say "Yakuake 已指向 ning.profile 并加入登录自启；重新登录后生效。"
  else
    say "未安装 Yakuake，跳过。安装后重跑本脚本即可。"
  fi
fi

# --- fcitx5 / Rime ----------------------------------------------------------
if ((DO_RIME)); then
  copy_asset "$REPO_ROOT/ricing/fcitx5/catppuccin-frappe-blue" \
    "$HOME/.local/share/fcitx5/themes/catppuccin-frappe-blue"
  copy_asset "$REPO_ROOT/ricing/fcitx5/classicui.conf" \
    "$HOME/.config/fcitx5/conf/classicui.conf"

  # 每个程序独立记忆输入状态：Konsole 可保持英文，其他程序仍可默认中文。
  fcitx_config="$HOME/.config/fcitx5/config"
  if [[ -f $fcitx_config ]]; then
    backup_copy "$fcitx_config"
    if ((DRY_RUN)); then
      say "[dry-run] 确保 fcitx5 ShareInputState=Program"
    else
      if grep -q '^ShareInputState=' "$fcitx_config"; then
        sed -i 's/^ShareInputState=.*/ShareInputState=Program/' "$fcitx_config"
      else
        sed -i '/^\[Behavior\]/a ShareInputState=Program' "$fcitx_config"
      fi
    fi
    say "fcitx5 已设为按程序记忆输入状态；在 Konsole 按一次 Ctrl+Space 切英文后即可记住。"
  fi
  say "Rime 皮肤与候选框配置已安装；执行 fcitx5 -r 或注销重登生效。"
fi

# --- Zen Browser ------------------------------------------------------------
if ((DO_ZEN)); then
  zen_root="$HOME/.var/app/app.zen_browser.zen/.zen"
  if [[ -d $zen_root ]]; then
    zen_profile="$(find "$zen_root" -maxdepth 2 -name prefs.js -printf '%h\n' 2>/dev/null | head -n 1)"
    if [[ -n $zen_profile ]]; then
      chrome="$zen_profile/chrome"
      run mkdir -p "$chrome"
      copy_asset "$REPO_ROOT/ricing/zen/userChrome.css" "$chrome/userChrome.css"
      copy_asset "$REPO_ROOT/ricing/zen/userContent.css" "$chrome/userContent.css"
      copy_asset "$REPO_ROOT/ricing/zen/zen-logo-frappe.svg" "$chrome/zen-logo-frappe.svg"
      userjs="$zen_profile/user.js"
      pref='user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);'
      if [[ -f $userjs ]] && grep -qF 'toolkit.legacyUserProfileCustomizations.stylesheets' "$userjs"; then
        say "Zen 的 user.js 已包含样式开关。"
      else
        backup_copy "$userjs"
        if ((DRY_RUN)); then
          say "[dry-run] 向 $userjs 追加样式开关"
        else
          printf '%s\n' "$pref" >>"$userjs"
          say "已向 Zen 的 user.js 追加样式开关。"
        fi
      fi
      say "Zen 主题已安装到：$chrome（重启 Zen 生效）。"
    else
      say "找到 Zen 目录但没找到 profile，跳过。"
    fi
  else
    say "未找到 Zen Flatpak 目录，跳过。"
  fi
fi

say ""
say "完成。需要你自己执行/重启的部分："
say "  - 重启 Konsole / Yakuake / Zen；fcitx5 -r；KWin 重启或注销后 Karousel 生效
  - 若刚装 Tiled Menu：在面板编辑模式里替换 Kickoff（本机已替换）"
say "  - 如果还没装：sudo apt install starship yakuake qml6-module-org-kde-notifications"
say "  - 回滚：./install.sh --restore $BACKUP_ROOT"

# --- Modern Flat（壁纸/字体/图标/光标/锁屏/GTK/splash） ------------------
if ((DO_DOLPHIN_OPACITY)) && [[ -x $REPO_ROOT/ricing/kde/apply-dolphin-opacity.sh ]]; then
  run "$REPO_ROOT/ricing/kde/apply-dolphin-opacity.sh"
fi

if ((DO_MODERN)) && [[ -x $REPO_ROOT/ricing/apply-modern-flat.sh ]]; then
  args=()
  ((DRY_RUN)) && args+=(--dry-run)
  "$REPO_ROOT/ricing/apply-modern-flat.sh" "${args[@]}"
fi
