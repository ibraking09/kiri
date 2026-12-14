#!/bin/sh
# 霧 KIRI greeter — list usable Wayland sessions as TSV: file  name  exec  desktop-names
# Follows XDG_DATA_DIRS order (first file with a given name wins), skips
# Hidden/NoDisplay entries and entries whose TryExec binary is missing.
tab=$(printf '\t')
seen=" "
old_ifs=$IFS; IFS=:
for d in ${XDG_DATA_DIRS:-/usr/local/share:/usr/share}; do
    IFS=$old_ifs
    for f in "$d"/wayland-sessions/*.desktop; do
        [ -f "$f" ] || continue
        b=${f##*/}
        case "$seen" in *" $b "*) continue ;; esac
        seen="$seen$b "
        awk -F= -v b="$b" '
            /^\[/ { sec = ($0 == "[Desktop Entry]"); next }
            !sec { next }
            $1 == "Name" && name == "" { name = substr($0, 6) }
            $1 == "Exec"         { ex = substr($0, 6) }
            $1 == "TryExec"      { tx = substr($0, 9) }
            $1 == "DesktopNames" { dn = substr($0, 14) }
            ($1 == "Hidden" || $1 == "NoDisplay") && $2 == "true" { hid = 1 }
            END { if (!hid && ex != "") printf "%s\t%s\t%s\t%s\t%s\n", b, name, ex, tx, dn }' "$f"
    done
    IFS=:
done | while IFS="$tab" read -r b n e t dn; do
    if [ -z "$t" ] || command -v "$t" >/dev/null 2>&1; then
        printf '%s\t%s\t%s\t%s\n' "$b" "$n" "$e" "$dn"
    fi
done
