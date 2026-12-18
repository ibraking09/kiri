#!/usr/bin/env bash
# 霧 KIRI — link this repo's configs into place.
#
#   ./install.sh            link everything, back up anything replaced
#   ./install.sh --dry-run  show what would happen, change nothing
#
# Anything that already exists at a target (and is not already the right
# symlink) is moved to backups/<timestamp>/ with its path preserved.
# Rollback: remove the symlinks and move the backed-up files back
# (see docs/manual.md → Recovery and rollback).
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$REPO/backups/$STAMP"
DRY=0
[[ "${1:-}" == "--dry-run" ]] && DRY=1

run() { if (( DRY )); then echo "  would: $*"; else "$@"; fi; }

link() {  # link <repo-relative source> <absolute target>
    local src="$REPO/$1" dst="$2"
    [[ -e "$src" ]] || { echo "missing source: $1" >&2; exit 1; }
    if [[ -L "$dst" && "$(readlink -f "$dst")" == "$(readlink -f "$src")" ]]; then
        echo "  ok    ${dst/#$HOME/~}"
        return
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
        local rel="${dst#$HOME/}"
        echo "  backup ${dst/#$HOME/~} → backups/$STAMP/$rel"
        run mkdir -p "$(dirname "$BACKUP/$rel")"
        run mv "$dst" "$BACKUP/$rel"
    fi
    echo "  link  ${dst/#$HOME/~} → $1"
    run mkdir -p "$(dirname "$dst")"
    run ln -s "$src" "$dst"
}

render() {  # render <repo-relative template> <absolute target>  (@HOME@ substitution)
    local src="$REPO/$1" dst="$2" tmp
    tmp="$(mktemp)"
    sed "s|@HOME@|$HOME|g" "$src" > "$tmp"
    if [[ -f "$dst" ]] && cmp -s "$tmp" "$dst"; then
        echo "  ok    ${dst/#$HOME/~}"; rm -f "$tmp"; return
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
        local rel="${dst#$HOME/}"
        echo "  backup ${dst/#$HOME/~} → backups/$STAMP/$rel"
        run mkdir -p "$(dirname "$BACKUP/$rel")"
        run mv "$dst" "$BACKUP/$rel"
    fi
    echo "  write ${dst/#$HOME/~}"
    run mkdir -p "$(dirname "$dst")"
    if (( DRY )); then rm -f "$tmp"; else mv "$tmp" "$dst"; fi
}

echo "== configs"
link config/hypr                 "$CFG/hypr"
link config/kitty                "$CFG/kitty"
link config/kiri                 "$CFG/kiri"
link config/quickshell/kiri      "$CFG/quickshell/kiri"
link config/kiri/env.conf        "$CFG/environment.d/10-kiri.conf"
link config/fastfetch            "$CFG/fastfetch"
link config/fish/conf.d/kiri.fish        "$CFG/fish/conf.d/kiri.fish"          # colours, transient prompt
link config/fish/functions/fish_prompt.fish "$CFG/fish/functions/fish_prompt.fish"  # (config.fish stays yours)
for v in gtk-3.0 gtk-4.0; do
    link config/gtk/settings.ini     "$CFG/$v/settings.ini"
    link config/gtk/kiri-colors.css  "$CFG/$v/kiri-colors.css"
done
link config/gtk/gtk.css              "$CFG/gtk-3.0/gtk.css"
link config/gtk/gtk4.css             "$CFG/gtk-4.0/gtk.css"
link config/gtk/kiri-vars.css        "$CFG/gtk-4.0/kiri-vars.css"
link config/qt6ct/colors         "$CFG/qt6ct/colors"
link config/gtksourceview/kiri.xml "$HOME/.local/share/gtksourceview-5/styles/kiri.xml"   # editor colour scheme
render config/qt6ct/qt6ct.conf.in "$CFG/qt6ct/qt6ct.conf"
render config/hypr/xdph.conf.in    "$REPO/config/hypr/xdph.conf"   # KIRI share picker (gitignored: holds $HOME)
render config/applications/kiri-extract.desktop.in "$HOME/.local/share/applications/kiri-extract.desktop"  # double-click extracts
for unit in "$REPO"/config/systemd/user/*.service; do
    link "config/systemd/user/$(basename "$unit")" "$CFG/systemd/user/$(basename "$unit")"
done

echo "== firefox (default profile: chrome/ + user.js)"
ffprof=""
for ffroot in "$CFG/mozilla/firefox" "$HOME/.mozilla/firefox"; do
    [[ -f "$ffroot/installs.ini" ]] || continue
    p="$(awk -F= '$1=="Default" { print $2; exit }' "$ffroot/installs.ini")"
    [[ -n "$p" && -d "$ffroot/$p" ]] && { ffprof="$ffroot/$p"; break; }
done
if [[ -n "$ffprof" ]]; then
    link config/firefox/chrome   "$ffprof/chrome"
    link config/firefox/user.js  "$ffprof/user.js"
    pgrep -x firefox >/dev/null && echo "  (restart Firefox to apply)"
else
    echo "  no Firefox profile yet: start Firefox once, then re-run install.sh"
fi

echo "== icon theme (KIRI-Papirus: Papirus-Dark with grey folders, user-level)"
if (( DRY )); then echo "  would: tools/make-icon-theme"; else "$REPO/tools/make-icon-theme" | sed 's/^/  /'; fi

echo "== desktop settings (gsettings → portals / GTK4)"
gs() { run gsettings set org.gnome.desktop.interface "$1" "$2"; }
gs gtk-theme      'adw-gtk3-dark'
gs color-scheme   'prefer-dark'
gs icon-theme     'KIRI-Papirus'
gs cursor-theme   'Bibata-Modern-Classic'
gs cursor-size    24
gs font-name      'Inter 10'
gs document-font-name 'Inter 10'
gs monospace-font-name 'JetBrainsMono Nerd Font 10'
gs font-antialiasing 'rgba'
gs font-hinting   'slight'
run gsettings set org.gnome.desktop.wm.preferences button-layout ':'
# folders open in Thunar (otherwise xdg-open picks kitty-open.desktop, a terminal)
run xdg-mime default thunar.desktop inode/directory
# images open in Loupe (an editor such as PhotoCraft would otherwise claim them);
# one xdg-mime call per type, as below
if [[ -f /usr/share/applications/org.gnome.Loupe.desktop ]]; then
    for t in $(sed -n 's/^MimeType=//p' /usr/share/applications/org.gnome.Loupe.desktop | tr ';' ' '); do
        run xdg-mime default org.gnome.Loupe.desktop "$t"
    done
fi
# text files open in GNOME Text Editor, with the KIRI scheme; the font is the system
# monospace font set above (use-system-font). Skipped until gnome-text-editor is installed.
if [[ -f /usr/share/applications/org.gnome.TextEditor.desktop ]]; then
    for t in $(sed -n 's/^MimeType=//p' /usr/share/applications/org.gnome.TextEditor.desktop | tr ';' ' '); do
        run xdg-mime default org.gnome.TextEditor.desktop "$t"
    done
fi
if gsettings list-schemas 2>/dev/null | grep -qx org.gnome.TextEditor; then
    run gsettings set org.gnome.TextEditor style-scheme 'kiri'
    run gsettings set org.gnome.TextEditor show-line-numbers true
    run gsettings set org.gnome.TextEditor highlight-current-line true
    run gsettings set org.gnome.TextEditor restore-session true
fi
# audio and video open in Celluloid (mpv underneath; mpv.desktop would otherwise claim some).
# Its desktop file lacks the current names of .avi, .mkv, .wav and .opus: added here.
CELLULOID=/usr/share/applications/io.github.celluloid_player.Celluloid.desktop
if [[ -f "$CELLULOID" ]]; then
    for t in $(sed -n 's/^MimeType=//p' "$CELLULOID" | tr ';' ' ') \
             video/vnd.avi video/matroska audio/vnd.wave audio/x-opus+ogg; do
        run xdg-mime default io.github.celluloid_player.Celluloid.desktop "$t"
    done
    # decode video on the GPU (falls back to the CPU for formats it can't do)
    run gsettings set io.github.celluloid-player.Celluloid mpv-options '--hwdec=auto-safe'
fi
# archives: double-click extracts them in place (kiri-extract.desktop). Thunar's
# right-click Extract Here/To still works: the archive plugin falls back to
# xarchiver, the installed app with a plugin helper; "Open With → Xarchiver"
# browses one. One xdg-mime call per type: several at once write a broken line.
if [[ -f /usr/share/applications/xarchiver.desktop ]]; then
    for t in $(sed -n 's/^MimeType=//p' "$REPO/config/applications/kiri-extract.desktop.in" | tr ';' ' '); do
        run xdg-mime default kiri-extract.desktop "$t"
    done
fi

# Thunar opens folders as a list (details view); the view menu / Ctrl+1–3 still switch
command -v xfconf-query >/dev/null && run xfconf-query -c thunar -p /default-view -n -t string -s ThunarDetailsView
# Thunar's stock "Open Terminal Here" action runs `exo-open --launch TerminalEmulator`, which
# needs xfce4-settings' preferred-applications helper (not installed): start kitty directly.
# Only that command is rewritten; other custom actions are left alone. Thunar reads the
# system copy until the user's exists, so the user's is created from it if missing.
UCA="$CFG/Thunar/uca.xml"
EXO_TERM='exo-open --working-directory %f --launch TerminalEmulator'
if [[ ! -f "$UCA" && -f /etc/xdg/Thunar/uca.xml ]]; then
    echo "  write ~/.config/Thunar/uca.xml (from /etc/xdg)"
    run mkdir -p "$CFG/Thunar"; run cp /etc/xdg/Thunar/uca.xml "$UCA"
fi
if [[ -f "$UCA" ]] && grep -qF "$EXO_TERM" "$UCA"; then
    echo "  backup ~/.config/Thunar/uca.xml → backups/$STAMP/.config/Thunar/uca.xml"
    run mkdir -p "$BACKUP/.config/Thunar"; run cp -a "$UCA" "$BACKUP/.config/Thunar/uca.xml"
    echo "  Thunar: Open Terminal Here → kitty"
    run sed -i "s|$EXO_TERM|kitty --directory %f|" "$UCA"
fi

echo "== directories"
run mkdir -p "$HOME/Pictures/Screenshots" "$HOME/Videos/Recordings" "$HOME/.local/state/kiri"

echo "== systemd user units"
run systemctl --user daemon-reload
# Services that belong to the session (WantedBy=graphical-session.target).
# Enabled only — they start with the next Hyprland session. hypridle in
# particular is never started from here, so installing cannot lock the screen.
ENABLE=(hyprpolkitagent.service kiri-clip-clear.service cliphist.service kiri-wallpaper.service kiri-udiskie.service kiri-playerctld.service kiri-shell.service kiri-helium.service hypridle.service)
for s in "${ENABLE[@]}"; do
    run systemctl --user enable "$s"
done

echo "done."
(( DRY )) && echo "(dry run — nothing changed)"
exit 0
