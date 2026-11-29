# Catppuccin SDDM（Frappé Blue）

来源：https://github.com/catppuccin/sddm（release v1.1.2，MIT）
本目录是 `catppuccin-frappe-blue-sddm.zip` 解压后的主题，字体改为 IBM Plex Sans 11。

## 安装（需要你执行 sudo）

```bash
sudo mkdir -p /usr/share/sddm/themes
sudo cp -a ~/.dotfiles/ricing/sddm/catppuccin-frappe-blue /usr/share/sddm/themes/
# 登录背景使用本地 01 壁纸（不会提交进仓库）
sudo cp ~/Pictures/ricing-shortlist/01-starry-blue.jpg \
  /usr/share/sddm/themes/catppuccin-frappe-blue/backgrounds/wall.jpg
sudo sed -i 's#Background="backgrounds/wall.png"#Background="backgrounds/wall.jpg"#' \
  /usr/share/sddm/themes/catppuccin-frappe-blue/theme.conf
```

然后关闭自动登录并启用主题：

```bash
# 备份
sudo cp -a /etc/sddm.conf /etc/sddm.conf.bak-$(date +%Y%m%d-%H%M%S)
sudo cp -a /etc/sddm.conf.d/20-kubuntu.conf /etc/sddm.conf.d/20-kubuntu.conf.bak-$(date +%Y%m%d-%H%M%S)

# 关闭 Autologin（只注释 User= 行）
sudo sed -i '/^\[Autologin\]/,/^\[/ s/^User=/# User=/' /etc/sddm.conf

# 主题（放在 20-kubuntu.conf 之后，后者不会覆盖）
sudo tee /etc/sddm.conf.d/99-catppuccin.conf >/dev/null <<'CONF'
[Theme]
Current=catppuccin-frappe-blue
CONF
```

注销/重启后测试；失败时把 `99-catppuccin.conf` 删掉并恢复备份。

## 依赖

Debian/Ubuntu：

```bash
sudo apt install qml-module-qtquick-layouts qml-module-qtquick-controls2 \
  qml-module-qtquick-window2 libqt6svg6
```

本机这些包已安装。
