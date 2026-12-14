# Restoring after a reinstall

How to get from an empty system disk back to this desktop. Allow about an hour, mostly downloads.

**The repo brings back** the desktop: packages, configs, wallpapers, login screen, default apps and the data SSD mounts.
**It doesn't hold your personal files**, browser profile, saved sign-ins or game saves. Copy those first (step 1).

## 1. Before you wipe anything

Skip this if the old system is already gone.

1. **Push the repo.** This should print `## main...origin/main` and nothing else:
   ```sh
   git -C ~/desktop-project fetch && git -C ~/desktop-project status -sb
   ```
   If it shows more, commit and `git push`.
2. **Copy your own files to a data SSD.** Close Helium and Steam first. About 3.6 GB in December 2026:
   ```sh
   cd ~
   rsync -aR --info=progress2 \
     Applications Music Pictures \
     .config/net.imput.helium .config/fish/config.fish \
     .local/share/PrismLauncher .local/share/keyrings .var/app .claude \
     desktop-project/notes \
     /mnt/SATA-SSD/home-backup/
   ```
   Add anything else you care about: `Documents`, `Projects`, `Videos`, `Downloads`, `.ssh`. The copy includes saved sign-ins, so delete it once everything works again.
3. **Check your game saves.** Steam Cloud covers many games, but not all.
4. **Write a CachyOS USB stick** ([cachyos.org/download](https://cachyos.org/download/)).

## 2. Install CachyOS

1. In the firmware settings, turn **Secure Boot off**, then boot the USB stick.
2. In the installer, choose:

   | | |
   |---|---|
   | Disk | **Samsung 970 EVO Plus 500GB only** |
   | Bootloader | systemd-boot |
   | Filesystem | btrfs |
   | Desktop | No desktop (the repo installs its own) |

> [!CAUTION]
> Don't touch the **970 PRO** and **860 PRO** (512 GB each). They hold your games and the backup from step 1. All three are Samsung drives of nearly the same size, so go by the model name.

3. Reboot and log in on the text screen. For Wi-Fi, run `nmtui`.

## 3. Restore the desktop

1. Update first, then reboot, so everything is installed against current packages:
   ```sh
   sudo pacman -Syu
   reboot
   ```
2. Download the repo and run the script. Keep the folder at `~/desktop-project`: the configs are links into it, so moving or deleting it later breaks the desktop.
   ```sh
   sudo pacman -S --needed git
   git clone https://github.com/ibraking09/kiri.git ~/desktop-project
   ~/desktop-project/bootstrap.sh
   ```
   It asks before each sudo step. Say yes to the login screen and the data SSDs; the SSDs are only mounted, never formatted. If it stops partway, run it again: it skips what's done.
3. Make suspend work on the NVIDIA card (without this, the screen freezes on wake):
   ```sh
   sudo ~/desktop-project/system/nvidia-suspend.sh
   ```
4. Copy your files back, if you made the backup in step 1:
   ```sh
   rsync -a --info=progress2 /mnt/SATA-SSD/home-backup/ ~/
   ```
   Saved sign-ins only unlock by themselves if your login password is the same as before.
5. `reboot`. You should land on the KIRI login screen.

> [!WARNING]
> Never run `setup-data-disks.sh` without `--fstab` to restore. That mode is for formatting new, empty disks. `bootstrap.sh` already uses the safe one.

## 4. Apps and the rest

- **Steam:** Settings → Storage → Add Drive, once for `/mnt/NVME-SSD` and once for `/mnt/SATA-SSD`. Installed games show up without downloading again.
- **Helium theme:** `chrome://extensions` → Developer mode → Load unpacked → `~/desktop-project/config/helium/kiri-theme`.
- **AppImages** (Epic Games Launcher, Bedrock on Linux), once for each file:
  ```sh
  ~/.config/kiri/bin/kiri-appimage add ~/Applications/EpicGamesLauncher.AppImage
  ```
- **Sober (Roblox):** `flatpak install flathub org.vinegarhq.Sober`
- **Spotifast** (from the AUR): `sudo pacman -S --needed paru && paru -S spotifast-bin`
- **PhotoCraft** comes from its own package repository. Set that up from [getartcraft.com](https://getartcraft.com), then `sudo pacman -S photocraft`.
- **Anti-cheat games (Fortnite):** these need Secure Boot and a special kernel. CachyOS's own tool sets up both and tells you what to do at each step, including when to switch Secure Boot back on. Run it again after every firmware change it asks for:
  ```sh
  sudo eac-setup
  sudo eac-status        # shows what's still missing
  ```
  Then stop a duplicate boot entry that doesn't pass the anti-cheat from coming back:
  ```sh
  sudo install -Dm644 ~/desktop-project/system/zz-hide-boot-entries.hook /etc/pacman.d/hooks/zz-hide-boot-entries.hook
  sudo rm -f /boot/loader/entries/linux-cachyos-eac.conf
  ```
  Guide: [CachyOS wiki, Easy Anti-Cheat](https://wiki.cachyos.org/configuration/easy_anti_cheat/).

## 5. Check that it worked

```sh
systemctl --user --failed                              # 0 loaded units
hyprctl configerrors                                   # prints nothing
findmnt /mnt/NVME-SSD; findmnt /mnt/SATA-SSD           # both listed
~/desktop-project/system/nvidia-suspend.sh --status    # UseKernelSuspendNotifiers: 0
```

Then try `Super + Space` (launcher), `Super + W` (wallpapers), `Super + Escape` (lock) and double-clicking a video.

## If something goes wrong

- **No login screen, or it loops:** `Ctrl + Alt + F2` gives you a text login. See [Recovery and rollback](manual.md#recovery-and-rollback).
- **The bar or launcher is missing:** `Super + Return` still opens a terminal. See [Troubleshooting](manual.md#troubleshooting).
- **Only the desktop is broken, not the system:** you don't need to reinstall. If `~/desktop-project` was deleted, clone it to the same place, run `./install.sh` in it and reboot.
