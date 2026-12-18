<p align="center">
  <img src="docs/screenshots/banner.webp" alt="kiri" width="100%">
</p>

<p align="center">
  My Hyprland setup on CachyOS.
</p>

<p align="center">
  <a href="#screenshots">Screenshots</a> &nbsp;·&nbsp;
  <a href="#keys">Keys</a> &nbsp;·&nbsp;
  <a href="#install">Install</a> &nbsp;·&nbsp;
  <a href="docs/manual.md">Manual</a>
</p>

<br>

<img src="docs/screenshots/desktop.webp" alt="Empty desktop: a snowy river village under a thin bar" width="100%">

I lowk made kiri because every other WM setup seemed either too complicated or had too much bloat in them, so this was a good middle ground of minimalism and actual usability. I also kept removing stuff I wasn't gonna use, like a now playing widget and a calculator in the launcher, so what's left is pretty much just what I need.

Kiri (霧) means mist in Japanese. The bar, launcher, notifications and login screen are all made in [Quickshell](https://quickshell.org).

## Screenshots

<img src="docs/screenshots/workspace.webp" alt="File manager, image viewer and terminal, tiled" width="100%">

<p align="center">
  <img src="docs/screenshots/launcher-session.webp" alt="Launcher and session menu" width="100%">
  <br><sub>Launcher and session menu</sub>
</p>

<p align="center">
  <img src="docs/screenshots/audio-calendar.webp" alt="Audio menu and calendar" width="100%">
  <br><sub>Audio and calendar, both open from the bar</sub>
</p>

<p align="center">
  <img src="docs/screenshots/sharing-terminal.webp" alt="Screen-share picker and terminal" width="100%">
  <br><sub>Screen sharing with live previews, and kitty with fastfetch</sub>
</p>

<p align="center">
  <img src="docs/screenshots/picker-clip.webp" alt="Scrolling through the wallpaper picker" width="100%">
  <br><sub>Wallpaper picker. <kbd>G</kbd> flips between the muted version and the original colours</sub>
</p>

<p align="center">
  <img src="docs/screenshots/login.webp" alt="Login screen" width="100%">
  <br><sub>Login screen. おかえり means "welcome back"</sub>
</p>

## Keys

| Keys | What it does |
|:--|:--|
| <kbd>Super</kbd> + <kbd>Space</kbd> | Launcher, then <kbd>Tab</kbd> for clipboard history |
| <kbd>Super</kbd> + <kbd>Return</kbd> | Terminal |
| <kbd>Super</kbd> + <kbd>1</kbd> to <kbd>4</kbd>, or scroll | Switch workspace |
| <kbd>Super</kbd> + <kbd>Q</kbd> | Close window |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>S</kbd> | Screenshot. The screen freezes while you pick an area |
| <kbd>Super</kbd> + <kbd>W</kbd> | Wallpapers |
| <kbd>Super</kbd> + <kbd>X</kbd> | Lock, suspend, log out, restart, shut down |

The rest are in [keybindings](docs/keybindings.md).

## What it runs on

| Part | What I use |
|:--|:--|
| Compositor | [Hyprland](https://hypr.land) 0.57, configured in Lua |
| Shell | [Quickshell](https://quickshell.org) |
| Lock and login | hyprlock, hypridle, greetd |
| Terminal | kitty, fish, fastfetch |
| Files | Thunar |
| Wallpaper | awww |
| Fonts | Inter, JetBrains Mono, Noto Serif CJK |
| Icons and cursor | Papirus with grey folders, Bibata |

## Install

> [!NOTE]
> This is set up for my PC: one 1440p monitor, an NVIDIA card and two extra SSDs. Have a look through the scripts before running them on yours.

On an up-to-date CachyOS:

```sh
sudo pacman -S --needed git
git clone https://github.com/ibraking09/kiri.git ~/desktop-project
~/desktop-project/bootstrap.sh
```

The script installs the packages, links the configs into `~/.config` and sets up the wallpapers. It asks before anything that needs sudo, and whatever it replaces goes to `backups/`. Don't move the folder afterwards, since the configs are links into it.

## More

- [Manual](docs/manual.md) for changing things, fixing things and undoing it all
- [Design notes](docs/design.md) with the colours, sizes and timings
- [Packages](docs/packages.md) and what each one is for
- [Restore guide](docs/restore.md) for reinstalling the whole PC

The wallpapers are prints by Kawase Hasui, Takahashi Shōtei and Ohara Koson ([credits](wallpapers/CREDITS.md)). Everything else is under the [MIT license](LICENSE).
