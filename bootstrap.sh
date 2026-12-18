#!/usr/bin/env bash
# 霧 KIRI — set the desktop up on a fresh CachyOS install (Hyprland edition or any).
#
#   git clone https://github.com/ibraking09/kiri.git ~/desktop-project && ~/desktop-project/bootstrap.sh
#
# Asks before every step that needs sudo or changes the system. Safe to run again:
# each step skips what is already done. Logs out nothing and reboots nothing.
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO"

ask()  { local a; read -rp "$1 [Y/n] " a; [[ -z "$a" || "$a" =~ ^[Yy] ]]; }
step() { printf '\n\033[1m── %s\033[0m\n' "$*"; }
list() { grep -vE '^\s*(#|$)' "$1"; }

[[ $EUID -ne 0 ]] || { echo "run as your user, not root (it asks for sudo when needed)" >&2; exit 1; }
command -v pacman >/dev/null || { echo "this expects CachyOS / Arch (pacman)" >&2; exit 1; }

step "1/7  packages (official repos only)"
missing=$(list packages/kiri.txt | while read -r p; do pacman -Q "$p" >/dev/null 2>&1 || echo "$p"; done)
if [[ -n "$missing" ]]; then
    echo "to install:" $missing
    ask "install them with sudo pacman?" && sudo pacman -S --needed $missing
else echo "all installed"; fi
apps=$(list packages/apps.txt | while read -r p; do pacman -Q "$p" >/dev/null 2>&1 || echo "$p"; done)
if [[ -n "$apps" ]]; then
    echo "your apps not installed yet:" $apps
    ask "install them too?" && sudo pacman -S --needed $apps
fi

step "2/7  configs, user services, theme (install.sh; backs up anything it replaces)"
./install.sh

step "3/7  wallpapers (from the repo, graded locally)"
if compgen -G "$HOME/.local/share/kiri/wallpapers/graded/*.jpg" >/dev/null; then echo "already there"
else tools/grade-wallpapers --restore; fi
[[ -n "$(~/.config/kiri/bin/kiri-wallpaper current 2>/dev/null)" ]] || \
    ~/.config/kiri/bin/kiri-wallpaper set "$HOME/.local/share/kiri/wallpapers/graded/03-ushibori-snow-night.jpg" || true

step "4/7  login screen (greetd + the KIRI greeter; ReGreet stays as a fallback)"
if [[ -d /etc/greetd/kiri-greeter ]]; then echo "already installed (re-run sudo system/install-system.sh after changing it)"
elif ask "install the login screen with sudo?"; then sudo system/install-system.sh; fi

step "5/7  data SSDs"
# --fstab only: on a reinstall the disks keep their data, so nothing is formatted here.
# (A brand-new empty disk: sudo system/setup-data-disks.sh, which erases after asking.)
found=0
for id in $(sed -n 's/^  "\([^ ]*\).*/\1/p' system/setup-data-disks.sh); do compgen -G "/dev/disk/by-id/$id-part1" >/dev/null && found=1; done
if (( found )) && ! grep -q 'KIRI data disk' /etc/fstab; then
    ask "add the existing data SSDs to fstab and mount them (no formatting)?" && sudo system/setup-data-disks.sh --fstab
else echo "nothing to do"; fi

step "6/7  Flatpak apps"
if command -v flatpak >/dev/null; then echo "flatpak present; reinstall your apps with: flatpak install flathub <app-id>"
else echo "flatpak not installed (packages/apps.txt)"; fi

step "7/7  by hand"
cat <<'EOF'
  • Log out and back in (or reboot) to start everything in the new session.
  • Helium: chrome://extensions → Developer mode → Load unpacked → config/helium/kiri-theme
    and Settings → System → "Continue running background apps when Helium is closed" on (instant Super+B)
  • AppImages: put them back with  ~/.config/kiri/bin/kiri-appimage add <file>
  • Steam libraries: Steam → Settings → Storage → Add Drive → /mnt/NVME-SSD and /mnt/SATA-SSD
  • Suspend on NVIDIA: sudo system/nvidia-suspend.sh, then reboot
  • Your files, other apps and anti-cheat games: docs/restore.md
EOF
echo; echo "done."
