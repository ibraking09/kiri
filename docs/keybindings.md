# Keybindings

`Super` = Windows key. The binds are set in `config/hypr/kiri/binds.lua`.
The ones marked ◇ need the shell running; `Super + Ctrl + R` restarts it.

## Apps
| Keys | Action |
|---|---|
| `Super + Return` | Terminal (kitty) |
| `Super + Space` | ◇ Launcher |
| `Super + E` | Files (Thunar) |
| `Super + B` | Browser (Helium) |

## Shell & session
| Keys | Action |
|---|---|
| `Super + V` | ◇ Clipboard history |
| `Super + N` | ◇ Notifications |
| `Super + Shift + N` | Night light on / off |
| `Super + W` | ◇ Wallpaper picker |
| `Super + X` | ◇ Session menu (lock · suspend · log out · restart · shut down) |
| `Super + Escape` | Lock screen |
| `Super + Ctrl + R` | Restart the shell |
| `Super + Ctrl + Shift + E` | Quit Hyprland, even if the shell is down |

## Windows
| Keys | Action |
|---|---|
| `Super + Q` | Close window |
| `Super + Shift + Q` | Force-kill window: for a frozen app that ignores `Super + Q` (no chance to save) |
| `Super + F` | Fullscreen |
| `Super + Shift + F` | Maximise (keeps bar and gaps) |
| `Super + Shift + Space` | Toggle floating |
| `Super + P` | Pin floating window to all workspaces |
| `Super + O` | Toggle split direction |
| `Super + ←↑→↓` or `H J K L` | Focus |
| `Super + Shift + ←↑→↓` / `H J K L` | Move window |
| `Super + Ctrl + ←↑→↓` / `H J K L` | Resize (hold to repeat) |
| `Alt + Tab` | Cycle windows |
| `Super + drag` | Move window with mouse |
| `Super + right-drag` | Resize window with mouse |

## Workspaces
| Keys | Action |
|---|---|
| `Super + 1 … 4` | Go to 一 Browsing · 二 Messaging · 三 Gaming · 四 Misc (press again to go back) |
| `Super + Shift + 1 … 4` | Move window there |
| `Super + scroll` | Next / previous workspace, one per wheel notch with no delay; stops at 1 and 4 (no wrap-around) |
| `Super + S` | Toggle scratchpad |
| `Super + Alt + S` | Send window to scratchpad |

## Capture
| Keys | Action |
|---|---|
| `Super + Shift + S` | Screenshot: the screen freezes, drag a region → saved to `~/Pictures/Screenshots` and copied to the clipboard (Esc cancels) |
| `Super + Shift + R` | Start / stop recording → `~/Videos/Recordings` (NVENC, 60 fps, desktop audio) |

## Media keys
Volume up/down/mute, mic mute, play/pause, next, previous, stop. Work on the lock screen too.

## Inside the shell's panels

| Where | Keys |
|---|---|
| Launcher | opens empty (just the search line) · type to find apps · `↑/↓` or `Ctrl + J/K` · `Enter` open · `Tab` apps ⇄ clipboard · `Delete` remove clipboard entry · `Esc` close |
| Power menu | `L` lock · `S` suspend · `E` log out · `R` restart · `P` shut down (press twice for destructive actions) · `←/→`/`Tab` + `Enter` · `Esc` close |
| Screen-share picker | Click a screen or window to select · double-click or `Enter` = share · `Tab` = next tab (Screens / Windows / Workspaces) · `Esc` or click outside = cancel |
| Tray icons | Left-click = app's main action · middle-click = secondary · right-click = its menu, in the sheet style (submenus open in place, "Back" returns) |
| Wallpaper picker (`Super + W`) | scroll wheel or `←/→` browse · left-click or `Enter` apply · `G` ink-wash ⇄ original (or click the switch) · `Esc` close |
| Sheets (audio, network, calendar, notifications, tray menus) | `Esc` or click outside closes · scroll on the bar's volume icon = volume, middle-click = mute |
| Notification (toast or in the list) | Left-click = go to it: runs the app's own action (e.g. open the chat) and brings its window forward, switching workspace if needed · right-click = dismiss · buttons = the app's extra actions |
| Screenshot notification | Click = show the file in Thunar · **Open** = open the image |
| Lock screen | type the password + `Enter` · `Esc` / `Ctrl + U` clears the field |

## Terminal (kitty)
| Keys | Action |
|---|---|
| `Ctrl + T` | New tab, in the current folder |
| `Ctrl + W` | Close the tab |
| `Ctrl + Shift + ←/→` | Previous / next tab (kitty default) |
| `Ctrl + C` | Stop the running command (unchanged) |
| `Alt + Backspace` | Delete the previous word (`Ctrl + W` now closes the tab) |

## Changed from Hyprland's default config
`Super + Q` closes the window; the terminal moved to `Super + Return`. `Super + C`, `Super + M`, `Super + R`, `Super + V` (float), `Super + J` (split) and workspaces 5–10 are gone.
