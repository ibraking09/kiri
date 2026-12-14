# Packages

Everything the desktop needs is in the official CachyOS and Arch repos. `bootstrap.sh` installs from two lists: `packages/kiri.txt` (the desktop) and `packages/apps.txt` (my apps).

## Desktop

| Package | For |
|---|---|
| `xdg-desktop-portal-hyprland` | Screen sharing; the gtk portal handles file dialogs |
| `hyprpolkitagent` | Password prompts |
| `qt5-wayland`, `qt6-wayland` | Qt apps on Wayland |
| `quickshell` | Bar, launcher, notifications, pickers, greeter |
| `hyprlock`, `hypridle` | Lock screen, idle |
| `hyprsunset` | Night light |
| `awww` | Wallpaper |
| `imagemagick` | Wallpaper grading and thumbnails |
| `wl-clipboard`, `cliphist` | Clipboard and its history |
| `grim`, `slurp` | Screenshots |
| `gpu-screen-recorder` | Recording with NVENC |
| `playerctl` | Media keys; `playerctld` makes them follow the last active player |
| `thunar`, `gvfs`, `tumbler` | Files, trash, thumbnails |
| `udiskie` | Automounting USB drives |
| `adw-gtk-theme`, `qt6ct` | GTK and Qt theming |
| `papirus-icon-theme`, `bibata-cursor-theme` | Icons, cursor |
| `inter-font`, `ttf-jetbrains-mono-nerd` | Fonts |
| `greetd`, `greetd-regreet`, `cage` | Login screen |
| `gnome-keyring` | Saved sign-ins, unlocked at login |
| `loupe` | Images |
| `gnome-text-editor` | Text files |
| `celluloid` | Audio and video (brings `mpv`) |

## Apps

| Package | Notes |
|---|---|
| `helium-browser-bin` | Main browser, from the cachyos repo |
| `discord`, `steam` | Open on workspaces 二 and 三 |
| `thunar-archive-plugin`, `xarchiver`, `7zip` | Archives in Thunar; double-click extracts |
| `flatpak` | Flathub apps. Sandboxed GTK3 ones need `org.gtk.Gtk3theme.adw-gtk3-dark` to match |

The full list is in `packages/apps.txt`.

`kiri-record` needs `jq`, which is only installed as a dependency of `scx-scheds`. If that ever goes, keep `jq` with `sudo pacman -D --asexplicit jq`.

## Tried and dropped

`alacritty` (kitty does the job), `satty` (never annotated screenshots), `firefox` (the theme is still in `config/firefox/`), `shader-slang` (kitty shader effects weren't worth it), `meld`, `btop` and the CachyOS graphical app stores.
