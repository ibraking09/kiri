#!/bin/sh
# 霧 KIRI — greeter launcher, run by greetd as the `greeter` user (see /etc/greetd/config.toml).
# Starts the Quickshell greeter in cage (-d: no client-side decorations). If it fails to start or crashes, falls
# back to ReGreet (still installed and configured), so there is always a login.
state=/var/lib/kiri-greeter
export XDG_STATE_HOME="$state" XDG_CACHE_HOME="$state/cache" XDG_DATA_HOME="$state/data"
export KIRI_GREETER_STATE="$state"
export XDG_DATA_DIRS=/usr/local/share/kiri-greeter:/usr/local/share:/usr/share
export XCURSOR_THEME=Bibata-Modern-Classic XCURSOR_SIZE=24
# no Qt title bar (the user session sets this in env.conf; the greeter account doesn't inherit it)
export QT_WAYLAND_DISABLE_WINDOWDECORATION=1

cage -d -s -m last -- qs -p /etc/greetd/kiri-greeter >"$state/greeter.log" 2>&1 && exit 0

echo "kiri-greeter exited with $? — falling back to ReGreet" >>"$state/greeter.log"
exec cage -d -s -m last -- regreet
