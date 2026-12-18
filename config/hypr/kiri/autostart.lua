-- Session start. Long-running components are systemd user services bound to
-- graphical-session.target (started by Hyprland via hyprland-session.target),
-- so they restart on failure and stop cleanly on logout:
--   hyprpolkitagent.service · cliphist.service · hypridle.service
--   kiri-shell.service (Quickshell) · kiri-wallpaper.service (awww) · kiri-udiskie.service
--   kiri-playerctld.service (media keys follow the last active player) · kiri-helium.service (browser preload)
-- Here we only push the session environment into systemd/dbus and apply the cursor.
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Classic 24")
end)
