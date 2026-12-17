#!/bin/bash
set -e
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y live-build
mkdir -p /work && cd /work

lb config \
  --distribution bookworm \
  --architectures amd64 \
  --binary-images iso-hybrid \
  --debian-installer none \
  --archive-areas "main contrib non-free non-free-firmware" \
  --bootappend-live "boot=live components quiet splash locales=pt_BR.UTF-8 keyboard-layouts=br timezone=America/Sao_Paulo"

mkdir -p config/package-lists
cat > config/package-lists/yt.list.chroot <<'EOF'
xorg
openbox
lightdm
chromium
chromium-l10n
tint2
network-manager
network-manager-gnome
pipewire-audio
pavucontrol
firmware-linux
firmware-misc-nonfree
firmware-iwlwifi
firmware-realtek
firmware-atheros
firmware-brcm80211
EOF

mkdir -p config/includes.chroot/etc/lightdm/lightdm.conf.d
cat > config/includes.chroot/etc/lightdm/lightdm.conf.d/50-live.conf <<'EOF'
[Seat:*]
autologin-user=user
autologin-user-timeout=0
autologin-session=openbox
EOF

mkdir -p config/includes.chroot/etc/xdg/openbox
cat > config/includes.chroot/etc/xdg/openbox/autostart <<'EOF'
tint2 &
nm-applet &
chromium --app=https://www.youtube.com --start-maximized \
  --no-first-run --password-store=basic &
EOF

lb build
cp /work/*.iso /out/
