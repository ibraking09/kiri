# 霧 kiri

My Hyprland desktop on CachyOS. Dark, mostly monochrome, with Japanese woodblock prints as wallpapers. *Kiri* means mist.

![The desktop: a snowy river print under a thin bar](docs/screenshots/01-desktop.jpg)

The bar, launcher, notifications, login screen and everything else you click on is one [Quickshell](https://quickshell.org) config. Colours come from a single palette file, with one red that only shows up when something is urgent, failed or recording.

![Files, an image viewer and a terminal, tiled](docs/screenshots/02-workspace.jpg)

| | |
|---|---|
| ![Launcher](docs/screenshots/03-launcher.jpg) | ![Session menu](docs/screenshots/07-power-menu.jpg) |
| ![Audio popup](docs/screenshots/04-audio-sheet.jpg) | ![Calendar popup](docs/screenshots/05-calendar-sheet.jpg) |
| ![Screen-share picker](docs/screenshots/08-share-picker.jpg) | ![Terminal](docs/screenshots/10-terminal.jpg) |

The wallpaper picker, with a key to flip between the muted version and the original colours:

![Scrolling through the wallpaper picker](docs/screenshots/11-wallpaper-picker.webp)

The login screen:

![Login screen](docs/screenshots/09-login.jpg)

## What's in it

| | |
|---|---|
| Compositor | Hyprland 0.57, Lua config |
| Bar, launcher, notifications, pickers, greeter | Quickshell |
| Lock and idle | hyprlock, hypridle |
| Login | greetd, with ReGreet as a fallback |
| Terminal | kitty, fish, fastfetch |
| Files | Thunar |
| Wallpaper | awww |
| Fonts | Inter, JetBrains Mono, Noto Serif CJK |
| Icons and cursor | Papirus with grey folders, Bibata |

## Install

This is built around my own machine (one 1440p monitor, an NVIDIA card, two data SSDs), so read the scripts before running them on yours. On an up-to-date CachyOS:

```sh
sudo pacman -S --needed git
git clone https://github.com/ibraking09/kiri.git ~/desktop-project
~/desktop-project/bootstrap.sh
```

It installs the packages, links the configs into `~/.config` and sets up the wallpapers. Anything it replaces is moved to `backups/`, and it asks before each step that needs sudo. Keep the folder where it is afterwards, because the configs are symlinks into it.

If you're wiping the PC, follow the [restore guide](docs/restore.md) instead. Personal files aren't in this repo.

## Docs

- [Keybindings](docs/keybindings.md)
- [Manual](docs/manual.md): changing things, troubleshooting, undoing it all
- [Restore guide](docs/restore.md): reinstalling from scratch
- [Design notes](docs/design.md): colours, sizes, timings
- [Packages](docs/packages.md)
- [Wallpaper credits](wallpapers/CREDITS.md): prints by Kawase Hasui and Takahashi Shōtei

## License

[MIT](LICENSE) for the configs and scripts. The wallpapers are separate; see their [credits](wallpapers/CREDITS.md).
