# 1. Update and base tools
sudo pacman -Syu
sudo pacman -S --needed curl git base-devel sof-firmware

# 2. PipeWire (before the apps, so they use it)
sudo pacman -S --needed pipewire pipewire-alsa pipewire-pulse pipewire-jack wireplumber alsa-utils pavucontrol
systemctl --user enable --now pipewire.socket pipewire-pulse.socket wireplumber.service   # no sudo

# 3. i3, Xorg, graphics and fonts
sudo pacman -S --needed i3 dmenu xorg-server xorg-xinit xorg-xauth mesa noto-fonts noto-fonts-emoji

# 4. yay
git clone https://aur.archlinux.org/yay.git
cd yay
makepkg -si
cd ..

# 5. ly
sudo pacman -S --needed ly
sudo systemctl enable ly@tty2.service
sudo systemctl disable getty@tty2.service

# 6. Prism Launcher + Java for different Minecraft versions
sudo pacman -S --needed prismlauncher jre25-openjdk jre21-openjdk jre17-openjdk jre8-openjdk

# 7. OBS (v4l2loopback and headers are for the virtual camera)
sudo pacman -S --needed obs-studio v4l2loopback-dkms linux-headers

# 8. kitty (extras are for showing images)
sudo pacman -S --needed kitty imagemagick python-pygments

# 9. Discord
sudo pacman -S --needed discord libpulse libnotify xdg-utils

# 10. VSCodium (AUR, prebuilt so it installs fast)
yay -S --needed vscodium-bin

sudo reboot
