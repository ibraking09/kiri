# Manual

Running, changing and repairing the desktop. Paths are relative to the repo (`~/desktop-project`) unless they start with `~` or `/`. Packages are listed in [packages.md](packages.md), shortcuts in [keybindings.md](keybindings.md).

## Where things are
```
desktop-project/
├── bootstrap.sh            fresh install: packages → install.sh → wallpapers → login screen → data disks
├── packages/               kiri.txt (the desktop), apps.txt (your apps): pacman-ready lists
├── install.sh              links config/ into ~/.config (backs up anything it replaces), enables user services,
│                           applies gsettings, builds the icon theme, writes generated files
├── theme/
│   ├── palette.toml        single source: colours, fonts, geometry
│   └── generate.py         → palette.lua / palette.conf / kitty / QML Theme / GTK css / qt6ct colours / editor scheme
├── config/                 symlinked into ~/.config
│   ├── hypr/               hyprland.lua + kiri/*.lua (env, monitors, input, look, motion, rules, binds,
│   │                       autostart, palette) · hyprlock.conf · hypridle.conf · hyprsunset.conf
│   │                       · xdph.conf.in (template → xdph.conf, gitignored: the share picker setting)
│   ├── kiri/
│   │   ├── env.conf        session environment (Hyprland + systemd user services read the same file)
│   │   ├── launcher-hidden apps the launcher doesn't show
│   │   └── bin/            kiri-screenshot · kiri-record · kiri-wallpaper · kiri-jdate (lock-screen date)
│   │                       · kiri-launch (apps in their own scope) · kiri-focus-app (notification clicks)
│   │                       · kiri-share-picker (portal → share-picker.qml)
│   │                       · kiri-extract (archives: extract in place) · kiri-appimage (AppImages → launcher)
│   ├── quickshell/kiri/    the shell: shell.qml, bar/ sheets/ launcher/ overlays/ components/ services/,
│   │                       Theme.qml (generated), Icons.qml (line icons), share-picker.qml
│   ├── systemd/user/       kiri-shell, kiri-wallpaper, kiri-udiskie, kiri-playerctld, kiri-helium, kiri-clip-clear
│   ├── kitty/  gtk/  qt6ct/  gtksourceview/ (KIRI scheme for GNOME Text Editor)
│   ├── fish/               conf.d/kiri.fish (colours, transient prompt) · functions/fish_prompt.fish
│   ├── fastfetch/          config.jsonc + kiri.png (ensō logo, tools/make-fastfetch-logo)
│   ├── applications/       kiri-extract.desktop.in (double-click on an archive extracts it)
│   ├── helium/kiri-theme/  Chromium colour theme for Helium (load unpacked, once)
│   └── firefox/            userChrome.css, userContent.css, user.js (optional; linked if Firefox is installed)
├── system/                 root-owned pieces, installed by `sudo system/install-system.sh`
│   ├── greeter/            KIRI login greeter (Quickshell) + run.sh (cage; falls back to ReGreet)
│   ├── greetd/             config.toml, regreet.toml + regreet.css (fallback), sessions/ (hides the uwsm entry)
│   ├── greeter.jpg         login background (tools/make-greeter)
│   ├── setup-data-disks.sh the two data SSDs → btrfs at /mnt/NVME-SSD and /mnt/SATA-SSD (fstab, monthly scrub)
│   ├── zz-hide-boot-entries.hook  pacman hook: removes a duplicate anti-cheat boot entry (docs/restore.md)
│   └── nvidia-suspend.sh   NVIDIA's own suspend/resume services instead of the driver's in-kernel path (--undo, --status)
├── tools/                  commons_fetch.py, grade-wallpapers, make-greeter, make_enso.py, make-icon-theme, make-fastfetch-logo
├── wallpapers/             originals/ (the 18 cropped prints, public domain), CREDITS.md, sources.txt, crops.tsv
├── docs/                   this manual, restore guide, keybindings, design notes, packages, the original prompt, screenshots/
└── backups/                (gitignored) everything install.sh replaced, by timestamp
```
Outside the repo: wallpapers in `~/.local/share/kiri/wallpapers/`; the generated icon theme in `~/.local/share/icons/KIRI-Papirus/`; shell state (DND, launcher usage) in `~/.local/state/quickshell/`; the current wallpaper path in `~/.local/state/kiri/`.

## Startup
1. **greetd** on tty1 runs `/etc/greetd/kiri-greeter/run.sh`, which starts the **KIRI greeter** (Quickshell) in **cage**. If it fails to start, it starts **ReGreet** instead, so you can always log in.
2. The greeter launches the last-used session (normally Hyprland; the session list is in the bottom-right corner).
3. **Hyprland** reads `~/.config/hypr/hyprland.lua`, loads the environment from `~/.config/kiri/env.conf`, pushes it to systemd/D-Bus, and starts `graphical-session.target`.
4. These user services start with the session and restart on failure: `kiri-shell` (Quickshell), `kiri-wallpaper` (awww + last wallpaper), `kiri-udiskie`, `kiri-playerctld` (media keys control the last active player), `kiri-helium` (keeps the browser ready), `hyprpolkitagent`, `cliphist`, `hypridle`.
   `kiri-clip-clear` runs once before them and empties the clipboard history and its image previews, so history lasts one login. To keep it across logins: `systemctl --user disable kiri-clip-clear`.
5. **Idle:** lock at 10 min (5 s grace: move the mouse to cancel), screen off at 12 min, never auto-suspend. Fullscreen windows and video players inhibit idle.

## Wallpapers
- **Change:** `Super + W` opens the picker: scroll wheel or ←/→ to browse, left-click or `Enter` applies (600 ms crossfade), `G` toggles between the ink-wash grade and the original. The choice is remembered; the lock screen follows it.
- **The set:** shin-hanga woodblock prints by Kawase Hasui, Takahashi Shōtei and Ohara Koson, public-domain museum and library scans (`wallpapers/CREDITS.md`).
- **Where:** `~/.local/share/kiri/wallpapers/{originals,graded,thumbs}`.
- **Add your own:** `tools/grade-wallpapers --add ~/Pictures/photo.jpg [name]` center-crops it to 16:9, scales it to 2560×1440, and writes the original, the ink-wash copy and both thumbnails. It shows up in the picker the next time you open it. For a hand-chosen crop, add a line to `wallpapers/crops.tsv` instead.
- **Rebuild everything:** `tools/grade-wallpapers --restore` (from the originals in the repo). From scratch: `python3 -I tools/commons_fetch.py wallpapers/sources.txt ~/.local/share/kiri/wallpapers/download 3840 && tools/grade-wallpapers`.
- **Login background:** after changing wallpaper, run `tools/make-greeter && sudo system/install-system.sh`.
- **Scripting:** `~/.config/kiri/bin/kiri-wallpaper set <file> | restore | current`.

## Changing the look
- **Colours, fonts, geometry:** edit `theme/palette.toml`, run `python3 theme/generate.py`, then `hyprctl reload`. The shell reloads by itself; kitty applies to new windows; GTK apps (and GNOME Text Editor's KIRI scheme) on restart.
- **Hyprland** (gaps, borders, blur, animations, rules, binds): `config/hypr/kiri/*.lua`; the file saves reload automatically. The config is **Lua** (syntax reference: `/usr/share/hypr/stubs/hl.meta.lua`), so `hyprland.conf` snippets found online don't apply. Check with `hyprland --verify-config -c ~/.config/hypr/hyprland.lua` and `hyprctl configerrors`.
- **Shell** (bar, sheets, launcher, notifications): `config/quickshell/kiri/`; it hot-reloads on save. Icons are SVG path data in `Icons.qml`.
- **Night light:** `Super + Shift + N` turns it on or off; every login starts with it off. The warmth is `temperature` in `config/hypr/hyprsunset.conf` (lower = warmer); turn it off and on to apply a change.
- **Lock screen:** `config/hypr/hyprlock.conf`. **Login screen:** `system/greeter/shell.qml`, then `sudo system/install-system.sh`.
- **Terminal:** `config/kitty/kitty.conf` (cursor trail, blink, scrolling), `config/fish/functions/fish_prompt.fish` (prompt), `config/fish/conf.d/kiri.fish` (syntax colours), `config/fastfetch/config.jsonc` (greeting). Your own `~/.config/fish/config.fish` is left alone. To skip fastfetch when a terminal opens, add `function fish_greeting; end` to the end of it.
- **Launcher apps:** `config/kiri/launcher-hidden` lists apps the launcher hides (desktop-file ids). They stay installed; delete a line to bring one back, and the launcher picks it up on save.
- **Icons:** `tools/make-icon-theme [grey|black|white|…]` rebuilds KIRI-Papirus (Papirus-Dark) with another folder colour.
- **Helium:** `chrome://extensions` → Developer mode → Load unpacked → `config/helium/kiri-theme`. It's colours only; Chromium draws its own accent from the theme. Undo: Settings → Appearance → Reset to default.
- **Helium preload:** `kiri-helium` starts Helium without a window at login, so `Super + B` opens one in about 0.1 s instead of 0.7 s. It needs Settings → System → "Continue running background apps when Helium is closed" switched on, and its tray icon is hidden in `bar/Tray.qml`. After a Helium update, `systemctl --user restart kiri-helium` (or logging in again) loads the new version; it closes open Helium windows. Undo: `systemctl --user disable --now kiri-helium` and switch the setting off.
- **Firefox** (optional, not installed now): `config/firefox/` restyles it if you install it again; re-run `./install.sh` to link it into the profile.

## Maintenance
- **Re-apply after pulling changes:** `./install.sh` (idempotent; `--dry-run` shows what it would do).
- **Services:** `systemctl --user status kiri-shell kiri-wallpaper kiri-udiskie kiri-playerctld kiri-helium hyprpolkitagent cliphist hypridle`.
- **AppImages:** `~/.config/kiri/bin/kiri-appimage add ~/Downloads/Some.AppImage` moves it to `~/Applications/`, reads its name and icon from inside the file (without running it) and adds it to the launcher. `… list` shows them; `… remove <name>` takes one out. They start with `GTK_USE_PORTAL=1`, so their Open/Browse dialogs are the system picker instead of the AppImage's own unthemed one. A newer version: `add` the new download, which replaces the old file.
- **Shell IPC** (scriptable): `qs -c kiri ipc show` lists targets, e.g. `qs -c kiri ipc call sheet toggle audio`, `… launcher toggle`, `… notifications dnd`.
- **How the shell behaves:**
  - Apps opened from the launcher run in their own systemd scope (`kiri-launch`), so restarting the shell never closes them.
  - Clicking a notification runs the app's action and brings its window forward (`kiri-focus-app`).
  - Screen sharing uses the KIRI picker (`share-picker.qml`). If it can't start, the stock picker appears, and it cancels itself after 2 minutes so it can't block later requests.

## Troubleshooting
| Symptom | What to do |
|---|---|
| Bar / launcher missing or frozen | `Super + Ctrl + R`, or `systemctl --user restart kiri-shell`. Log: `journalctl --user -u kiri-shell` |
| A Hyprland change did nothing or broke something | `hyprctl configerrors`; `hyprland --verify-config -c ~/.config/hypr/hyprland.lua`. Log: `$XDG_RUNTIME_DIR/hypr/*/hyprland.log` |
| Screen-share picker never appears | A request may be stuck: `systemctl --user restart xdg-desktop-portal-hyprland` (clears queued requests). To use the stock picker instead: delete `config/hypr/xdph.conf`, then restart the portal |
| Clicking a notification doesn't bring the app forward | The app's window class must resemble its desktop entry or app name. Test: `~/.config/kiri/bin/kiri-focus-app <desktop-entry> <app-name>` |
| No wallpaper after login | `systemctl --user restart kiri-wallpaper`; `kiri-wallpaper current` shows the remembered path |
| Lock screen shows red "lockdead" | tty2 → `hyprctl --instance 0 dispatch 'hl.dsp.exec_cmd("hyprlock")'`, then unlock on tty1. Last resort: `hyprctl --instance 0 eval 'hl.clear_crashed_lockscreen()'` |
| Password refused although correct | faillock: 3 failures in 15 min lock the account for 10 min. Wait, or as root: `faillock --user $USER --reset`. Ending hyprlock from outside (`pkill -USR1 hyprlock`) also counts as a failure |
| Login screen looks plain (ReGreet) | The KIRI greeter failed to start; see `/var/lib/kiri-greeter/greeter.log`. You can still log in |
| A folder (e.g. a USB stick's "Browse directory") opens in a terminal | `xdg-mime default thunar.desktop inode/directory` (install.sh sets this) |
| Thunar's "Open Terminal Here" says it can't find a fallback terminal emulator | Re-run `./install.sh` (it points the action at kitty), then `thunar --quit` and reopen Thunar |
| No "Extract Here" when right-clicking an archive | Thunar keeps running in the background: `thunar --quit`, then reopen it (plugins load at start) |
| Double-clicking an archive doesn't extract it | `xdg-mime query default application/zip` should say `kiri-extract.desktop`; re-run `./install.sh`. To browse an archive instead: right-click → Open With → Xarchiver |
| A Flatpak app doesn't appear in the launcher | `Super + Ctrl + R` (restarts the shell, which re-reads `XDG_DATA_DIRS`) |
| Screen stays frozen after a screenshot | `qs -c kiri ipc call freeze stop` (or `Super + Ctrl + R`) |
| An app says the "system credential store is unavailable" or forgets its sign-in | `busctl --user status org.freedesktop.secrets` should find gnome-keyring. If not: `sudo pacman -S gnome-keyring && sudo system/install-system.sh`, then log out and in |
| Steam downloads stuck well below line speed | Steam may be using a single slow cache. Run `download_sources` in the Steam console (`steam://open/console`) and, if everything comes from one host, point that host at `0.0.0.0` in `/etc/hosts` |
| Tray menu or icon missing | The app must support StatusNotifierItem; restart the shell to re-register |
| Qt apps unthemed | Check `QT_QPA_PLATFORMTHEME=qt6ct` in `~/.config/kiri/env.conf`; run `qt6ct` to inspect |
| Quickshell warns "built against Qt X but the system has Qt Y" | Harmless until it crashes. If it does, wait for (or rebuild) the next quickshell package |

## Known limitations
- **Lock-screen screenshots aren't possible** (hyprlock blocks capture). The login greeter shares its layout.
- **Helium's accent colour** (focus ring, primary buttons) stays Chromium's generated lavender: a theme can only set colours, and GTK mode gave yellow-green.
- **Notification focus** works by matching window classes; apps whose class looks nothing like their name won't be brought forward (their own action still runs).
- **Suspend works, with one caveat.** It needs NVIDIA's own suspend services (`sudo system/nvidia-suspend.sh`, then reboot; the CachyOS default froze Hyprland on wake). The driver still logs a sync error at wake, and an app that was drawing at that moment can hang (kitty did once): force-kill it with `Super + Shift + Q` (a frozen app ignores `Super + Q`) and reopen. Idle never suspends, so suspend only happens if you choose it.
- **VRR is off.** On NVIDIA with this LG panel, fullscreen-only VRR flickered in games and in Discord screen share. The display runs a fixed 165 Hz.
- **Quickshell** was built against Qt 6.12.0 while the system has 6.12.1; it works, but a future Qt update may need a quickshell rebuild.
- **Single-monitor tuning.** Multi-monitor should work (the bar and sheets are per-screen) but hasn't been tested.

## Recovery and rollback
Reinstalling the whole system: [restore guide](restore.md).

A plain text login is always on another TTY: **Ctrl + Alt + F2**.

| Problem | Fix |
|---|---|
| Hyprland won't start | tty2 → `mv ~/.config/hypr ~/.config/hypr.off && mkdir ~/.config/hypr && cp /usr/share/hypr/hyprland.lua ~/.config/hypr/` → log in again. Or roll back just the Hyprland config: `git -C ~/desktop-project checkout <commit> -- config/hypr` |
| Greeter doesn't appear or loops | tty2 → `sudo ~/desktop-project/system/install-system.sh --uninstall` → reboot (plain TTY login; then `start-hyprland`) |
| A change broke something | Every step is a commit: `git -C ~/desktop-project log --oneline`, then `git checkout <commit> -- <path>` and re-run `./install.sh` |
| Frozen screen after waking from suspend (lock screen or desktop, no cursor) | `system/nvidia-suspend.sh --status` should show the three services enabled and `UseKernelSuspendNotifiers: 0`; if not, `sudo system/nvidia-suspend.sh` + reboot. To recover now: tty2 → `sudo reboot` |
| One app frozen after waking from suspend | The driver's wake-up sync error caught it mid-frame. Force-kill it with `Super + Shift + Q` and reopen (it ignores `Super + Q`); the rest of the session is fine |
| A data SSD fails or is removed | Boot continues (`nofail`, 10 s timeout). To stop mounting it: `sudo system/setup-data-disks.sh --undo` (removes the fstab entries and scrub timers; data untouched; fstab backed up) |
| No shell and no terminal | `Super + Return` opens kitty; `Super + Ctrl + Shift + E` exits Hyprland |

**Full rollback** (back to the system as it was before KIRI):
1. `systemctl --user disable --now kiri-shell kiri-wallpaper kiri-udiskie kiri-playerctld kiri-helium hypridle hyprsunset hyprpolkitagent cliphist kiri-clip-clear`
2. Remove the links this repo created (`find ~/.config ~/.config/mozilla -maxdepth 3 -lname "$HOME/desktop-project/*"` lists them; this includes the Firefox profile's `chrome` and `user.js`), then move the originals back from `backups/<timestamp>/`.
3. Reset the desktop settings: `for k in gtk-theme color-scheme icon-theme cursor-theme cursor-size font-name document-font-name monospace-font-name font-antialiasing font-hinting; do gsettings reset org.gnome.desktop.interface $k; done`
4. Folder, archive, image, text and media defaults: delete the `inode/directory=thunar.desktop`, `…=kiri-extract.desktop`, `image/…=org.gnome.Loupe.desktop`, `text/…=org.gnome.TextEditor.desktop` and `…=io.github.celluloid_player.Celluloid.desktop` lines in `~/.config/mimeapps.list`, and `rm ~/.local/share/applications/kiri-extract.desktop`. Thunar list view: `xfconf-query -c thunar -p /default-view -r`.
5. Remove the generated icon theme: `rm -r ~/.local/share/icons/KIRI-Papirus`
6. Restart the portal so the stock share picker returns: `systemctl --user restart xdg-desktop-portal-hyprland`
7. Login screen: `sudo system/install-system.sh --uninstall` (restores the original greetd config and disables greetd)
8. Helium: Settings → Appearance → Reset to default.
9. Packages: optional, see [packages.md](packages.md); nothing is removed automatically.
