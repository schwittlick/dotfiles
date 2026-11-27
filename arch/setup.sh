#!/usr/bin/env bash
# Installs packages and system settings on a fresh Arch install.
# Safe to re-run. Regenerate the lists before migrating:
#   pacman -Qqen > pacman.txt
#   pacman -Qqem | grep -v -- '-debug$' > yay.txt
set -euo pipefail
cd "$(dirname "$0")"

sudo sed -i 's/^#Color/Color/' /etc/pacman.conf
# makepkg builds a -debug package for every AUR package by default: slow and unused.
sudo sed -i 's/^\(OPTIONS=.*\) debug/\1 !debug/' /etc/makepkg.conf
sudo pacman --needed --noconfirm -Syu git openssh base-devel

if ! command -v yay >/dev/null; then
	tmp=$(mktemp -d)
	git clone https://aur.archlinux.org/yay.git "$tmp/yay"
	(cd "$tmp/yay" && makepkg -si --noconfirm)
	rm -rf "$tmp"
	yay -Y --gendb
fi

sudo pacman -S --needed - < pacman.txt

sudo systemctl enable --now sshd avahi-daemon bluetooth docker NetworkManager
systemctl --user enable --now syncthing
# docker without sudo, uucp for serial ports (arduino, picotool), input for evdev
sudo usermod -aG docker,uucp,input "$USER"

# Swap on zram, sized to half of RAM. The sysctls tell the kernel that swap is
# cheap (Arch wiki, zram). The new size applies after a reboot.
sudo tee /etc/systemd/zram-generator.conf >/dev/null <<'EOF'
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
EOF
sudo tee /etc/sysctl.d/99-vm-zram-parameters.conf >/dev/null <<'EOF'
vm.swappiness = 180
vm.watermark_boost_factor = 0
vm.watermark_scale_factor = 125
vm.page-cluster = 0
EOF
sudo sysctl --system >/dev/null

# Resolve *.local hostnames via avahi.
if ! grep -q mdns /etc/nsswitch.conf; then
	sudo sed -i 's/^hosts: mymachines /&mdns4_minimal [NOTFOUND=return] /' /etc/nsswitch.conf
fi

# The installer would append PATH lines to ~/.bashrc, which is a file in this
# repo; .bashrc already puts ~/.local/bin on PATH.
if ! command -v uv >/dev/null; then
	curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh
fi

# Last: AUR builds break when upstream changes, and a failure here stops the
# script, so everything above is done by then. Rerun the script after fixing.
yay -S --needed - < yay.txt
