#!/usr/bin/env bash
# Arch post-install: i3 + ly + apps. Run as your normal user, not with sudo.
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your normal user (makepkg refuses to run as root)." >&2
    exit 1
fi

install() { sudo pacman -S --needed "$@"; }

echo "==> Updating and installing base tools"
sudo pacman -Syu
install curl git base-devel sof-firmware

echo "==> PipeWire"
install pipewire pipewire-alsa pipewire-pulse pipewire-jack wireplumber alsa-utils pavucontrol
systemctl --user enable pipewire.socket pipewire-pulse.socket wireplumber.service

echo "==> i3, Xorg, graphics and fonts"
install i3 dmenu xorg-server xorg-xinit xorg-xauth mesa noto-fonts noto-fonts-emoji

echo "==> yay"
if ! command -v yay >/dev/null; then
    build_dir=$(mktemp -d)
    git clone https://aur.archlinux.org/yay.git "$build_dir/yay"
    (cd "$build_dir/yay" && makepkg -si)
    rm -rf "$build_dir"
fi

echo "==> ly"
install ly
sudo systemctl enable ly@tty2.service
sudo systemctl disable getty@tty2.service

echo "==> Apps"
install prismlauncher jre25-openjdk jre21-openjdk jre17-openjdk jre8-openjdk
install obs-studio v4l2loopback-dkms linux-headers
install kitty imagemagick python-pygments
install discord libpulse libnotify xdg-utils
yay -S --needed vscodium-bin

echo "==> Done. Reboot with: sudo reboot"
