#!/usr/bin/env bash
# 霧 KIRI — system-level pieces (needs root):  sudo ./system/install-system.sh
#
# Installs greetd + ReGreet config and enables greetd FOR THE NEXT BOOT ONLY.
# It never starts greetd: greetd.service conflicts with getty@tty1, so starting
# it inside a running TTY-launched session would end that session.
#
# Undo:  sudo ./system/install-system.sh --uninstall
#        (disables greetd, restores the backed-up /etc/greetd files and removes the
#        keyring lines from /etc/pam.d/greetd)
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo" >&2; exit 1; }

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
G=/etc/greetd
PAM=/etc/pam.d/greetd
MARK="# KIRI: unlock the credential store (gnome-keyring) with the login password"

pam_keyring_add() {   # optional lines: login still works if the keyring has a problem
    [[ -f /usr/lib/security/pam_gnome_keyring.so ]] || { echo "  gnome-keyring not installed: skipped"; return; }
    if grep -q 'pam_gnome_keyring' "$PAM"; then echo "  already set in $PAM"; return; fi
    cp -a "$PAM" "$PAM.kiri-bak-$STAMP"
    awk -v m="$MARK" '
        { print }
        /^auth[[:space:]]+include[[:space:]]+system-local-login/    { print m; print "auth       optional     pam_gnome_keyring.so" }
        /^session[[:space:]]+include[[:space:]]+system-local-login/ { print m; print "session    optional     pam_gnome_keyring.so auto_start" }
    ' "$PAM.kiri-bak-$STAMP" > "$PAM"
    echo "  $PAM: keyring unlock added (backup $PAM.kiri-bak-$STAMP)"
}
pam_keyring_remove() { [[ -f "$PAM" ]] && sed -i "\|^$MARK\$|{N;d}" "$PAM" && echo "  removed keyring lines from $PAM"; }

if [[ "${1:-}" == "--uninstall" ]]; then
    systemctl disable greetd.service || true
    for f in config.toml regreet.toml regreet.css; do
        # the oldest backup is the pre-KIRI original
        orig="$(ls -1tr "$G/$f".kiri-bak-* 2>/dev/null | head -1 || true)"
        if [[ -n "$orig" ]]; then cp -a "$orig" "$G/$f"; echo "restored $G/$f from $orig"
        elif [[ "$f" == regreet.css ]]; then rm -f "$G/$f"; fi
    done
    pam_keyring_remove
    rm -rf /usr/local/share/kiri-greeter "$G/kiri-greeter" /var/lib/kiri-greeter
    echo "greetd disabled; next boot returns to plain TTY login on tty1."
    exit 0
fi

echo "== greetd config"
for f in config.toml regreet.toml regreet.css; do
    if [[ -f "$G/$f" ]] && ! cmp -s "$REPO/system/greetd/$f" "$G/$f"; then
        cp -a "$G/$f" "$G/$f.kiri-bak-$STAMP"
        echo "  backup $G/$f → $G/$f.kiri-bak-$STAMP"
    fi
    install -m 0644 -o root -g root "$REPO/system/greetd/$f" "$G/$f"
    echo "  installed $G/$f"
done

echo "== KIRI greeter (Quickshell) → $G/kiri-greeter"
install -d -m 0755 "$G/kiri-greeter"
install -m 0644 "$REPO/system/greeter/shell.qml" "$REPO/system/greeter/GIcon.qml" \
                "$REPO/config/quickshell/kiri/Theme.qml" "$REPO/config/quickshell/kiri/Icons.qml" "$G/kiri-greeter/"
install -m 0755 "$REPO/system/greeter/run.sh" "$REPO/system/greeter/sessions.sh" "$G/kiri-greeter/"
install -d -m 0755 -o greeter -g greeter /var/lib/kiri-greeter
echo "  installed $G/kiri-greeter (state: /var/lib/kiri-greeter, log: /var/lib/kiri-greeter/greeter.log)"

echo "== greeter session list (masks the uwsm entry)"
install -d -m 0755 /usr/local/share/kiri-greeter/wayland-sessions
install -m 0644 "$REPO/system/greetd/sessions/hyprland-uwsm.desktop" \
    /usr/local/share/kiri-greeter/wayland-sessions/hyprland-uwsm.desktop
echo "  installed /usr/local/share/kiri-greeter/wayland-sessions/hyprland-uwsm.desktop"

echo "== greeter wallpaper directory"
install -d -m 0755 /usr/share/backgrounds/kiri
if [[ -f "$REPO/system/greeter.jpg" ]]; then
    install -m 0644 "$REPO/system/greeter.jpg" /usr/share/backgrounds/kiri/greeter.jpg
    echo "  installed greeter.jpg"
fi

echo "== credential store: unlock gnome-keyring at login (PAM)"
pam_keyring_add

echo "== enable greetd for next boot (not started now)"
systemctl enable greetd.service
echo
echo "Done. Nothing changes until you reboot."
echo "Recovery if the greeter fails: Ctrl+Alt+F2 → log in → sudo $REPO/system/install-system.sh --uninstall"
