#!/usr/bin/env bash
# Apply a conflict-free Karousel keymap.
#
# KDE's defaults already own Meta+A/D/W/S, Meta+numbers, Meta+R,
# Meta+Home/End, Meta+Shift+S, etc.  Karousel's defaults therefore either
# trigger KDE actions or are silently unregistered.  This script moves the
# commonly used Karousel actions to Meta+Ctrl/Alt/Shift combinations that
# are not claimed by KDE (verified with isGlobalShortcutAvailable).
#
# Usage:
#   ./karousel-shortcuts.sh             apply
#   ./karousel-shortcuts.sh --dry-run   print only
#
# It is safe to re-run: existing matching bindings are left alone.
set -euo pipefail

DRY_RUN=0
case ${1:-} in
  --dry-run) DRY_RUN=1 ;;
  -h|--help) sed -n '2,14p' "$0"; exit 0 ;;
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
# Digits mean the top-row number keys.  The space and arrow keys are
# intentionally avoided: Home/End/PageUp/PageDown are far away on many
# laptops, and the number row is already used by KDE for task switching.
read -r -d '' MAPPING <<'EOF' || true
karousel-focus-left|Meta+Ctrl+H|335544392
karousel-focus-right|Meta+Ctrl+L|335544396
karousel-focus-up|Meta+Ctrl+K|335544395
karousel-focus-down|Meta+Ctrl+J|335544394
karousel-window-move-left|Meta+Shift+H|301989960
karousel-window-move-right|Meta+Shift+L|301989964
karousel-window-move-up|Meta+Shift+K|301989963
karousel-window-move-down|Meta+Shift+J|301989962
karousel-column-move-left|Meta+Alt+Shift+H|436207688
karousel-column-move-right|Meta+Alt+Shift+L|436207692
karousel-column-toggle-stacked|Meta+Alt+X|402653272
karousel-cycle-preset-widths|Meta+Alt+Shift+R|436207698
karousel-cycle-preset-widths-reverse|Meta+Alt+Shift+E|436207685
karousel-column-width-maximize|Meta+Alt+M|402653261
karousel-column-width-minimize|Meta+Alt+Shift+M|436207693
karousel-grid-scroll-start|Meta+Alt+Shift+A|436207681
karousel-grid-scroll-end|Meta+Alt+Shift+D|436207684
karousel-focus-start|Meta+Alt+Comma|402653228
karousel-focus-end|Meta+Alt+Period|402653230
karousel-columns-squeeze-left|Meta+Alt+Q|402653265
karousel-columns-squeeze-right|Meta+Alt+E|402653253
karousel-focus-1|Meta+Alt+1|402653233
karousel-focus-2|Meta+Alt+2|402653234
karousel-focus-3|Meta+Alt+3|402653235
karousel-focus-4|Meta+Alt+4|402653236
karousel-focus-5|Meta+Alt+5|402653237
karousel-focus-6|Meta+Alt+6|402653238
karousel-focus-7|Meta+Alt+7|402653239
karousel-focus-8|Meta+Alt+8|402653240
karousel-focus-9|Meta+Alt+9|402653241
karousel-column-move-to-column-1|Meta+Alt+Shift+1|436207665
karousel-column-move-to-column-2|Meta+Alt+Shift+2|436207666
karousel-column-move-to-column-3|Meta+Alt+Shift+3|436207667
karousel-column-move-to-column-4|Meta+Alt+Shift+4|436207668
karousel-column-move-to-column-5|Meta+Alt+Shift+5|436207669
karousel-column-move-to-column-6|Meta+Alt+Shift+6|436207670
karousel-column-move-to-column-7|Meta+Alt+Shift+7|436207671
karousel-column-move-to-column-8|Meta+Alt+Shift+8|436207672
karousel-column-move-to-column-9|Meta+Alt+Shift+9|436207673
EOF

# Read the third field (label) from the existing KGlobalAccel entry.
label_for() {
  local action="$1" line label
  line=$(grep -m1 "^${action}=" "$CFG" || true)
  [[ -n $line ]] || return 1
  label=${line#*,none,}
  [[ $label != "$line" ]] || return 1
  printf '%s\n' "$label"
}

query_shortcut() {
  local action="$1" label="$2" out
  out=$(dbus-send --session --print-reply \
    --dest=org.kde.kglobalaccel /kglobalaccel \
    org.kde.KGlobalAccel.shortcut \
    "array:string:${COMPONENT},${action},${COMPONENT_LABEL},${label}" 2>/dev/null || true)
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

# Direct fallback for a fresh install where KWin/Karousel has not registered
# its actions yet (they are loaded at login).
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

if ((DRY_RUN)); then
  echo "[dry-run] 目标文件：$CFG"
else
  cp -a "$CFG" "${CFG}.bak-$(date +%Y%m%d-%H%M%S)"
fi

changed=0
while IFS='|' read -r action seq code; do
  [[ -n $action ]] || continue
  label=$(label_for "$action" || true)
  if [[ -z $label ]]; then
    echo "SKIP  $action：配置中没有条目"
    continue
  fi

  current=$(query_shortcut "$action" "$label" || true)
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
