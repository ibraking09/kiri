# Design notes

The values behind the look, so new parts match the old ones. Colours, fonts and sizes live in `theme/palette.toml`; `theme/generate.py` writes them out for Hyprland, Quickshell, kitty, GTK, Qt and the text editor.

Ground rules:

- An empty desktop shows the wallpaper and the bar, nothing else.
- The interface is grey. Colour belongs to the wallpaper, apart from the red used for urgent notifications, failed logins and recording.
- One popup style, one icon style, one animation curve.
- Text has to stay readable over any wallpaper.

## Colours

| Name | Hex | Used for |
|---|---|---|
| `ink` | `#0c0c0d` | Darkest black: lock screen dim, terminal background |
| `charcoal` | `#141416` | Bar and popups |
| `graphite` | `#1c1d20` | Hover |
| `slate` | `#26272b` | Selected rows, slider tracks |
| `ash` | `#62646a` | Disabled and decorative only; too dim for body text (3.1:1) |
| `stone` | `#8b8d93` | Secondary text |
| `silver` | `#b8b9bd` | Body text, icons |
| `washi` | `#e8e4dc` | Main text, active items |
| `shu` | `#d0583f` | Urgent, error, recording |
| `kogane` | `#c9a66b` | Warning |
| `koke` | `#93a88d` | Success, connected |

Opacity: bar and popups are charcoal at 0.68, text-heavy surfaces (launcher, notifications) at 0.82. Borders are washi at 0.08, or 0.14 on a popup's top edge. Full-screen dimming is ink at 0.55.

## Type and icons

| Use | Font |
|---|---|
| Interface | Inter, 13 px (12 secondary, 11 for caps labels), tabular figures |
| Japanese text | Noto Serif CJK JP: workspace numbers, calendar months, lock screen date |
| Terminal | JetBrainsMono Nerd Font, 11.5 pt |
| Lock screen clock | Inter Display ExtraLight, 132 px |

Icons are 1.5 px line drawings on a 16 px grid, stored as SVG paths in `Icons.qml`. Tray and launcher icons are desaturated; a launcher icon gets its colour back when selected.

## Sizes

| | |
|---|---|
| Bar | 32 px, full width, square corners |
| Window gaps | 4 px inner, 12 px outer |
| Popups | 8 px below the bar, 16 px padding, 32 px rows |
| Corner radius | 4 for rows and inputs, 8 for windows and popups, 12 for the launcher and session menu |
| Window border | 1 px: silver at 0.45 when active, washi at 0.07 otherwise |
| Shadow | range 20, power 3, black at 0.38 (0.22 inactive), 6 px down |

## Blur

Size 7, 3 passes, noise 0.018, contrast 0.92, brightness 0.82, vibrancy 0.12. It applies to the bar, popups, launcher, notifications, session menu and kitty (background at 0.88). Browsers, video, games and image viewers stay opaque, and unfocused windows don't fade.

## Animation

Everything uses `cubic-bezier(0.22, 1, 0.36, 1)`, with `(0.4, 0, 1, 1)` for closing. No bounce.

| | |
|---|---|
| Window open / close | 220 / 140 ms |
| Move, resize | 200 ms |
| Workspace switch | 260 ms |
| Border colour | 300 ms |
| Popups | 160 to 180 ms in, 120 ms out |
| Notifications | 200 ms |
| Wallpaper change | 600 ms crossfade |

Hyprland's own layer animation is off for the shell's windows, since QML already animates them.

## Parts

**Bar.** Launcher button and workspaces on the left, clock in the middle, tray, audio, network, notifications and power on the right. Spacing does the grouping; there are no pills or separators. Fullscreen windows cover it.

**Launcher.** 600 px wide, 22 % down the screen, up to 7 results. It opens empty and fills in as you type, ranked by match and how often you launch the app. `Tab` switches to clipboard history.

**Notifications.** 360 px cards at the top right, three at most, the rest go to the list. They last 5 seconds, or until dismissed if urgent.

**Wallpaper picker.** A small card at the bottom (1080 px wide) with the selection at 336×189 and its neighbours at 224×126, always 14 px apart. It loops from 8 wallpapers up.

**Screenshots.** The screen is captured first and shown as a still, so the region you pick is cropped from that exact frame.

**Screen-share picker.** Replaces Hyprland's. Tabs for screens, windows and workspaces, with live previews.

**Lock and login.** Same layout: clock and password field in the left third, vertical Japanese text on the right. The greeter is in `system/greeter/`, runs in cage, and falls back to ReGreet if it fails. To preview it without logging out: `KIRI_GREETER_DEMO=1 KIRI_GREETER_BG=system/greeter.jpg cage -- qs -p <staged dir>`.

**Terminal.** Two-line prompt: folder and git state, then `❯`, which turns red after a failed command. Finished prompts shrink to one line.

**Night light.** 4200 K, on a key. No schedule or indicator.

## Wallpapers

Landscapes without people in focus, 2560×1440 or larger, with a known artist and source. The muted versions are made by `tools/grade-wallpapers`: saturation 60 %, blacks lifted to about 5 %, a gentle S-curve and fine grain. The grain is blended with *overlay* because soft-light in ImageMagick 7.1.2 isn't neutral at 50 % grey and blows out the image.

## Gaming and display

- Fullscreen windows lose blur, shadow and rounding. Steam and games open on workspace 三.
- VRR is off: it flickered on this monitor, in games and in Discord screen share.
- `render.cm_auto_hdr = 0`, otherwise fullscreen video switches the monitor's colour mode and flashes black.
- The shell shouldn't poll faster than once a second. Idle use is about 1 % CPU and 413 MiB.
