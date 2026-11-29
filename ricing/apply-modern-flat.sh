#!/usr/bin/env bash
# Modern Flat / Fluent 的用户级外观：壁纸、字体、图标、光标、锁屏、GTK、splash。
# 不调用 sudo，不重启图形会话。SDDM 需要单独运行 ricing/sddm/install-sddm.sh。
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
DRY=0
[[ ${1:-} == --dry-run ]] && DRY=1
BK="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)/modern-flat"

say() { printf '%s\n' "$*"; }
run() {
  if ((DRY)); then printf '[dry-run]'; printf ' %q' "$@"; printf '\n'; else "$@"; fi
}
backup() {
  local f="$1"; [[ -e $f ]] || return 0
  if ((DRY)); then say "[dry-run] 备份 $f"; return 0; fi
  mkdir -p "$BK"; cp -a "$f" "$BK/$(basename "$f")"
}
kw() { # file group key value
  if ((DRY)); then say "[dry-run] kwriteconfig6 $1 [$2] $3=$4"; else
    kwriteconfig6 --file "$1" --group "$2" --key "$3" "$4"
  fi
}
kw_nested() { # file key value group...
  local file="$1" key="$2" val="$3"; shift 3
  local args=(--file "$file")
  local g
  for g in "$@"; do args+=(--group "$g"); done
  if ((DRY)); then say "[dry-run] kwriteconfig6 $file $* $key=$val"; else
    kwriteconfig6 "${args[@]}" --key "$key" "$val"
  fi
}

WP="$HOME/Pictures/ricing-shortlist/01-starry-blue.jpg"
LOCK_WP="$HOME/Pictures/Collections/凉宫春日/wallhaven-e43634.png"
TERM_WP="$HOME/Pictures/ricing-shortlist/04-megumin-gray.webp"
FONT='IBM Plex Sans,11,-1,5,50,0,0,0,0,0'

say "== Modern Flat：桌面 / 字体 / 锁屏 =="
if [[ -f $WP ]]; then
  run plasma-apply-wallpaperimage "$WP"
else
  say "缺少桌面壁纸 $WP，跳过。"
fi

for k in font menuFont toolBarFont smallestReadableFont taskbarFont; do
  backup "$HOME/.config/kdeglobals"
  kw "$HOME/.config/kdeglobals" General "$k" "$FONT"
done
backup "$HOME/.config/kdeglobals"
kw "$HOME/.config/kdeglobals" WM activeFont "$FONT"

backup "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
for kv in 'fontFamily=IBM Plex Sans' 'fontSize=14' 'fontWeight=600'; do
  kw_nested "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc" \
    "${kv%%=*}" "${kv#*=}" Containments 27 Applets 28 Configuration General
done

backup "$HOME/.config/kscreenlockerrc"
kw "$HOME/.config/kscreenlockerrc" Greeter alwaysShowClock false
kw "$HOME/.config/kscreenlockerrc" Greeter hideClockWhenIdle true
kw "$HOME/.config/kscreenlockerrc" Greeter showMediaControls false
if [[ -f $LOCK_WP ]]; then
  for k in Image PreviewImage; do
    kw_nested "$HOME/.config/kscreenlockerrc" "$k" "file://$LOCK_WP" Greeter Wallpaper org.kde.image General
  done
  kw_nested "$HOME/.config/kscreenlockerrc" DynamicMode 0 Greeter Wallpaper org.kde.image General
  kw_nested "$HOME/.config/kscreenlockerrc" FillMode 2 Greeter Wallpaper org.kde.image General
else
  say "缺少锁屏壁纸 $LOCK_WP，跳过锁屏图。"
fi

say "== 图标 / 光标 =="
if [[ -d $HOME/.local/share/icons/Papirus-Dark ]]; then
  backup "$HOME/.config/kdeglobals"; kw "$HOME/.config/kdeglobals" Icons Theme Papirus-Dark
else
  say "Papirus-Dark 未安装，保留当前图标主题。"
fi
if [[ -d $HOME/.local/share/icons/catppuccin-frappe-blue-cursors ]]; then
  backup "$HOME/.config/kcminputrc"
  kw "$HOME/.config/kcminputrc" Mouse cursorTheme catppuccin-frappe-blue-cursors
  kw "$HOME/.config/kcminputrc" Mouse cursorSize 32
else
  say "Catppuccin 光标未安装，保留当前光标。"
fi

say "== Konsole / Yakuake 04 背景 =="
if [[ -f $TERM_WP ]]; then
  run mkdir -p "$HOME/.local/share/konsole"
  run cp -a "$ROOT/ricing/konsole/catppuccin-frappe-terminal.colorscheme" \
    "$HOME/.local/share/konsole/catppuccin-frappe-terminal.colorscheme"
  backup "$HOME/.local/share/konsole/ning.profile"
  run cp -a "$ROOT/ricing/konsole/ning.profile" "$HOME/.local/share/konsole/ning.profile"
  backup "$HOME/.config/konsolerc"
  kw "$HOME/.config/konsolerc" 'Desktop Entry' DefaultProfile ning.profile
  say "终端 scheme 已指向 $TERM_WP；新开 Konsole/Yakuake 生效。"
else
  say "缺少终端背景 $TERM_WP，保留当前终端主题。"
fi

say "== GTK =="
GTK_THEME="$HOME/.local/share/themes/catppuccin-frappe-blue-standard+default"
if [[ -d $GTK_THEME ]]; then
  for d in "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0"; do
    if ((DRY)); then say "[dry-run] 写 $d/settings.ini"; else
      mkdir -p "$d"; backup "$d/settings.ini"
      cat > "$d/settings.ini" <<'INI'
[Settings]
gtk-theme-name=catppuccin-frappe-blue-standard+default
gtk-icon-theme-name=Papirus-Dark
gtk-font-name=IBM Plex Sans 11
gtk-cursor-theme-name=catppuccin-frappe-blue-cursors
gtk-cursor-theme-size=32
gtk-application-prefer-dark-theme=1
INI
    fi
  done
else
  say "Catppuccin GTK 主题未安装，跳过 GTK settings。"
fi

say "== Splash =="
SPLASH="$ROOT/ricing/kde/splash/Catppuccin-Frappe-Blue-splash"
if [[ -d $SPLASH ]]; then
  run mkdir -p "$HOME/.local/share/plasma/look-and-feel"
  run cp -a "$SPLASH" "$HOME/.local/share/plasma/look-and-feel/"
  backup "$HOME/.config/ksplashrc"
  kw "$HOME/.config/ksplashrc" KSplash Theme Catppuccin-Frappe-Blue-splash
  kw "$HOME/.config/ksplashrc" KSplash Engine ksplashqml
fi

say "完成。锁屏/图标/光标/SDDM 需要注销或重启后完全生效。"
say "SDDM（需 sudo）：bash $ROOT/ricing/sddm/install-sddm.sh"
