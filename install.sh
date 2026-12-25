sudo pacman -Syu 
sudo pacman -S curl base-devel sof-firmware i3
git clone https://aur.archlinux.org/yay,git
cd yay
makepkg -si

yay -S ly
sudo systemctl enable ly@tty2

sudo pacman -S prism-luancher
yay -S obs-studio vscodium kitty discord
