-- Window and layer rules: workspaces, transparency, games.

------------------------------------------------------------------ workspaces
-- Four dedicated workspaces: 一 Browsing · 二 Messaging · 三 Gaming · 四 Misc
for i = 1, 4 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "DP-1", persistent = true, default = (i == 1) })
end

------------------------------------------------------------- general hygiene
hl.window_rule({
    name  = "suppress-maximize",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    -- Don't lock / blank the screen while something is fullscreen (video, games).
    name  = "idle-inhibit-fullscreen",
    match = { class = ".*" },
    idle_inhibit = "fullscreen",
})

hl.window_rule({
    -- Fix XWayland drag-and-drop ghost windows.
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

----------------------------------------------------------- app placement
hl.window_rule({ name = "ws1-browser",   match = { class = "^(helium|firefox|chromium|brave-browser|zen)$" }, workspace = "1" })
hl.window_rule({ name = "ws2-messaging", match = { class = "^(discord|vesktop|Signal|signal|org.telegram.desktop|Element|thunderbird)$" }, workspace = "2" })
hl.window_rule({ name = "ws3-gaming",    match = { class = "^(steam|steam_app_.*|gamescope|lutris|heroic|com.heroicgameslauncher.hgl|EpicGamesLauncher|epicgameslauncher\\.exe|BedrockOnLinux|bedrock-on-linux)$" }, workspace = "3" })
hl.window_rule({ name = "ws4-misc",      match = { class = "^(spotifast)$" }, workspace = "4" })

------------------------------------------------------------ floating utilities
local floaters = "^(pavucontrol|org.pulseaudio.pavucontrol|nm-connection-editor|blueman-manager|hyprpolkitagent|org.hyprland.hyprpolkitagent|qt6ct|xdg-desktop-portal-gtk)$"
hl.window_rule({
    name  = "float-utilities",
    match = { class = floaters },
    float  = true,
    center = true,
    size   = "880 600",
})

hl.window_rule({
    name  = "float-dialogs",
    match = { title = "^(Open File|Open Files|Save As|Save File|Select a File|Choose Files|File Upload|Open Folder|Confirm to replace files|File Operation Progress)(.*)$" },
    float  = true,
    center = true,
})

hl.window_rule({
    name  = "float-pip",
    match = { title = "(?i)^picture[- ]in[- ]picture$" },   -- Firefox "Picture-in-Picture", Chromium/Helium "Picture in picture"
    float = true,
    pin   = true,
    size  = "640 360",
    move  = "monitor_w-652 monitor_h-372",
})

---------------------------------------------------------------- gaming
hl.window_rule({
    -- Games: no decoration cost, never blurred, never idle-locked.
    name  = "games",
    match = { class = "^(steam_app_.*|gamescope)$" },
    no_blur      = true,
    no_shadow    = true,
    rounding     = 0,
    idle_inhibit = "always",
})

------------------------------------------------------------------ shell layers
-- Quickshell surfaces (namespace "kiri-*") animate themselves in QML;
-- Hyprland only provides the blur behind their glass.
hl.layer_rule({
    name  = "kiri-glass",
    match = { namespace = "^kiri-.*" },
    blur         = true,
    ignore_alpha = 0.4,   -- keep QML drop shadows (alpha ≤ 0.32) out of the blur mask
    no_anim      = true,
})
