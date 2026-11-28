#!/usr/bin/env bash
# Apply a small, conflict-free Karousel keymap.
#
# KDE already owns Meta+A/D/W/S, Meta+numbers, Meta+R, Meta+Shift+S, etc.
# Karousel's default bindings therefore either trigger KDE actions or are
# silently dropped.  This script keeps only the everyday actions:
#
#   focus:        Meta+Ctrl+H/J/K/L
#   move window:  Meta+Shift+H/J/K/L
#   move column:  Meta+Alt+H/L
#   start/end:    Meta+Alt+Comma/Period
#   scroll:       Meta+Alt+A/D
#   width:        Meta+Alt+=/- (wider/narrower)
#   floating:     Meta+Space (KDE/Karousel default, untouched)
#
# Width in/out is kept on Meta+Alt+=/-.  Preset cycling, stacking,
# squeezing, centring, screen switch and the number-row jumps are
# deliberately unbound: they either need a column indicator or add
# shortcuts this setup does not use.
#
# Meta+Alt+L is owned by KDE's keyboard-layout switcher.  This machine has
# only the `us` layout, so that shortcut is useless here; the script removes
# it (with a backup of kglobalshortcutsrc) and gives L to Karousel.  If you
# later add a second layout, rebind the layout switcher in System Settings.
#
# Usage:
#   ./karousel-shortcuts.sh             apply
#   ./karousel-shortcuts.sh --dry-run   print only
#
# Safe to re-run: identical bindings are left alone.
set -euo pipefail

DRY_RUN=0
case ${1:-} in
  --dry-run) DRY_RUN=1 ;;
  -h|--help) sed -n '2,30p' "$0"; exit 0 ;;
  "") ;;
  *) echo "未知参数：$1" >&2; exit 1 ;;
esac

CFG="${XDG_CONFIG_HOME:-$HOME/.config}/kglobalshortcutsrc"
COMPONENT="kwin"
COMPONENT_LABEL="KWin"

command -v dbus-send >/dev/null 2>&1 || {
  echo "找不到 dbus-send；跳过快捷键设置。" >&2
  exit 0
}
[[ -f $CFG ]] || {
  echo "找不到 $CFG；请先登录一次 KDE 桌面。" >&2
  exit 0
}

# action|sequence|QKeySequence integer
read -r -d '' MAPPING <<'EOF' || true
karousel-focus-left|Meta+Ctrl+H|335544392
karousel-focus-right|Meta+Ctrl+L|335544396
karousel-focus-up|Meta+Ctrl+K|335544395
karousel-focus-down|Meta+Ctrl+J|335544394
karousel-window-move-left|Meta+Shift+H|301989960
karousel-window-move-right|Meta+Shift+L|301989964
karousel-window-move-up|Meta+Shift+K|301989963
karousel-window-move-down|Meta+Shift+J|301989962
karousel-column-move-left|Meta+Alt+H|402653256
karousel-column-move-right|Meta+Alt+L|402653260
karousel-focus-start|Meta+Alt+Comma|402653228
karousel-focus-end|Meta+Alt+Period|402653230
karousel-grid-scroll-left-column|Meta+Alt+A|402653249
karousel-grid-scroll-right-column|Meta+Alt+D|402653252
karousel-column-width-increase|Meta+Alt+=|402653245
karousel-column-width-decrease|Meta+Alt+-|402653229
EOF

# Actions we intentionally keep.  Everything else under `karousel-*` is
# unbound so old bindings do not linger in kglobalshortcutsrc.
KEEP=" karousel-focus-left karousel-focus-right karousel-focus-up karousel-focus-down karousel-window-move-left karousel-window-move-right karousel-window-move-up karousel-window-move-down karousel-column-move-left karousel-column-move-right karousel-focus-start karousel-focus-end karousel-grid-scroll-left-column karousel-grid-scroll-right-column karousel-column-width-increase karousel-column-width-decrease karousel-window-toggle-floating "

label_for() {
  local action="$1" line label
  line=$(grep -m1 "^${action}=" "$CFG" || true)
  [[ -n $line ]] || return 1
  label=${line#*,none,}
  [[ $label != "$line" ]] || return 1
  printf '%s\n' "$label"
}

query_shortcut() {
  local action="$1" label="$2"
  dbus-send --session --print-reply \
    --dest=org.kde.kglobalaccel /kglobalaccel \
    org.kde.KGlobalAccel.shortcut \
    "array:string:${COMPONENT},${action},${COMPONENT_LABEL},${label}" 2>/dev/null ||
    true
}

query_code() {
  local action="$1" label="$2" out
  out=$(query_shortcut "$action" "$label")
  grep -o 'int32 [0-9]*' <<<"$out" | head -1 | awk '{print $2}'
}

shortcut_available() {
  local code="$1" out
  out=$(dbus-send --session --print-reply \
    --dest=org.kde.kglobalaccel /kglobalaccel \
    org.kde.KGlobalAccel.isGlobalShortcutAvailable \
    "int32:${code}" "string:${COMPONENT}" 2>/dev/null || true)
  grep -q 'boolean true' <<<"$out"
}

set_shortcut() {
  local action="$1" label="$2" code="$3" out got
  out=$(dbus-send --session --print-reply \
    --dest=org.kde.kglobalaccel /kglobalaccel \
    org.kde.KGlobalAccel.setShortcut \
    "array:string:${COMPONENT},${action},${COMPONENT_LABEL},${label}" \
    "array:int32:${code}" uint32:4 2>/dev/null || true)
  got=$(grep -o 'int32 [0-9]*' <<<"$out" | head -1 | awk '{print $2}')
  [[ ${got:-} == "$code" ]]
}

write_config_fallback() {
  local action="$1" label="$2" seq="$3"
  command -v kwriteconfig6 >/dev/null 2>&1 || return 1
  if ((DRY_RUN)); then
    echo "[dry-run] kwriteconfig6 [kwin] $action = $seq"
    return 0
  fi
  kwriteconfig6 --file "$CFG" --group "$COMPONENT" --key "$action" \
    "${seq},none,${label}"
}

unbind_action() {
  local action="$1" label current out
  label=$(label_for "$action" || true)
  [[ -n $label ]] || label="Karousel"
  current=$(query_code "$action" "$label" || true)
  [[ -n $current ]] || return 0

  if ((DRY_RUN)); then
    echo "[dry-run] UNBIND $action"
    return 0
  fi

  out=$(dbus-send --session --print-reply \
    --dest=org.kde.kglobalaccel /kglobalaccel \
    org.kde.KGlobalAccel.setShortcut \
    "array:string:${COMPONENT},${action},${COMPONENT_LABEL},${label}" \
    array:int32: uint32:4 2>/dev/null || true)
  if grep -q 'int32' <<<"$out"; then
    echo "FAIL  $action：无法解绑" >&2
    return 1
  fi
  if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file "$CFG" --group "$COMPONENT" --key "$action" \
      "none,none,${label}"
  fi
  echo "OFF   $action"
}

# KDE's keyboard-layout switcher owns Meta+Alt+L.  With a single `us`
# layout it does nothing, so free it for Karousel's move-column-right.
unbind_kde_layout_switch() {
  local id current
  id="array:string:KDE Keyboard Layout Switcher,Switch to Last-Used Keyboard Layout,键盘布局切换器,切换到上次使用过的键盘布局"
  current=$(dbus-send --session --print-reply \
    --dest=org.kde.kglobalaccel /kglobalaccel \
    org.kde.KGlobalAccel.shortcut "$id" 2>/dev/null || true)
  grep -q 'int32' <<<"$current" || return 0

  if ((DRY_RUN)); then
    echo "[dry-run] UNBIND KDE Keyboard Layout Switcher: Switch to Last-Used Keyboard Layout"
    return 0
  fi

  dbus-send --session --print-reply \
    --dest=org.kde.kglobalaccel /kglobalaccel \
    org.kde.KGlobalAccel.setShortcut "$id" array:int32: uint32:4 >/dev/null 2>&1 || true
  if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file "$CFG" --group "KDE Keyboard Layout Switcher" \
      --key "Switch to Last-Used Keyboard Layout" \
      "none,none,切换到上次使用过的键盘布局"
  fi
  echo "OFF   KDE keyboard layout switch (Meta+Alt+L)"
}

if ((DRY_RUN)); then
  echo "[dry-run] 目标文件：$CFG"
else
  cp -a "$CFG" "${CFG}.bak-$(date +%Y%m%d-%H%M%S)"
fi

# Remove bindings that are not part of the small map.  This also cleans up
# the old 30+ shortcut version of this script.
while IFS= read -r action; do
  [[ -n $action ]] || continue
  case $KEEP in
    *" $action "*) ;;
    *) unbind_action "$action" || true ;;
  esac
done < <(grep -o '^karousel-[A-Za-z0-9-]*' "$CFG" | sort -u)

unbind_kde_layout_switch

changed=0
while IFS='|' read -r action seq code; do
  [[ -n $action ]] || continue
  label=$(label_for "$action" || true)
  if [[ -z $label ]]; then
    echo "SKIP  $action：配置中没有条目"
    continue
  fi

  current=$(query_code "$action" "$label" || true)
  if [[ $current == "$code" ]]; then
    echo "OK    $action = $seq"
    continue
  fi

  if ! shortcut_available "$code"; then
    echo "BUSY  $action $seq：已被其它全局快捷键占用，跳过"
    continue
  fi

  if ((DRY_RUN)); then
    echo "[dry-run] SET $action = $seq"
    changed=$((changed + 1))
    continue
  fi

  if set_shortcut "$action" "$label" "$code"; then
    echo "SET   $action = $seq"
    changed=$((changed + 1))
  elif write_config_fallback "$action" "$label" "$seq"; then
    echo "CONF  $action = $seq（KWin 重启后生效）"
    changed=$((changed + 1))
  else
    echo "FAIL  $action $seq：KGlobalAccel 未接受，且无法写入配置"
  fi
done <<<"$MAPPING"

if ((DRY_RUN)); then
  echo "[dry-run] 共 $changed 项会变更。"
elif ((changed)); then
  echo "已更新 $changed 项；若快捷键未立即生效，注销/重登一次。"
else
  echo "所有目标快捷键已是期望值。"
fi
