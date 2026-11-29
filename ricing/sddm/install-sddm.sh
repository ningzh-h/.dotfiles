#!/usr/bin/env bash
# 需要你手动执行：sudo bash ricing/sddm/install-sddm.sh
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
THEME="$ROOT/ricing/sddm/catppuccin-frappe-blue"
WP="$HOME/Pictures/ricing-shortlist/01-starry-blue.jpg"
TS="$(date +%Y%m%d-%H%M%S)"

if [[ $EUID -ne 0 ]]; then
  echo "请用 sudo 运行：sudo bash $0" >&2
  exit 1
fi

echo "== 备份 SDDM 配置 =="
[[ -f /etc/sddm.conf ]] && cp -a /etc/sddm.conf "/etc/sddm.conf.bak-$TS"
[[ -f /etc/sddm.conf.d/20-kubuntu.conf ]] && cp -a /etc/sddm.conf.d/20-kubuntu.conf "/etc/sddm.conf.d/20-kubuntu.conf.bak-$TS"

echo "== 安装主题 =="
mkdir -p /usr/share/sddm/themes
rm -rf /usr/share/sddm/themes/catppuccin-frappe-blue
cp -a "$THEME" /usr/share/sddm/themes/catppuccin-frappe-blue
chown -R root:root /usr/share/sddm/themes/catppuccin-frappe-blue

if [[ -f $WP ]]; then
  cp "$WP" /usr/share/sddm/themes/catppuccin-frappe-blue/backgrounds/wall.jpg
  sed -i 's#Background="backgrounds/wall.png"#Background="backgrounds/wall.jpg"#' \
    /usr/share/sddm/themes/catppuccin-frappe-blue/theme.conf
fi

echo "== 关闭自动登录 =="
if [[ -f /etc/sddm.conf ]]; then
  sed -i '/^\[Autologin\]/,/^\[/ s/^User=/# User=/' /etc/sddm.conf
fi

echo "== 启用主题（覆盖 20-kubuntu.conf） =="
cat > /etc/sddm.conf.d/99-catppuccin.conf <<'CONF'
[Theme]
Current=catppuccin-frappe-blue
CONF

echo "已安装。注销或重启后检查 SDDM；失败时删除 99-catppuccin.conf 并恢复备份。"
echo "当前主题：$(grep -R '^Current=' /etc/sddm.conf /etc/sddm.conf.d 2>/dev/null | tail -1 || true)"
