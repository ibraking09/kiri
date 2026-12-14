-- Keybindings. Documented in docs/keybindings.md — keep both in sync.
local mod  = "SUPER"
local bin  = os.getenv("HOME") .. "/.config/kiri/bin/"
local qs   = "qs -c kiri ipc call "
local exec = hl.dsp.exec_cmd
local b    = function(keys, dsp, opts) hl.bind(keys, dsp, opts) end

------------------------------------------------------------------ apps
b(mod .. " + Return", exec("kitty"),                 { desc = "Terminal" })
b(mod .. " + Space",  exec(qs .. "launcher toggle"), { desc = "Launcher" })
b(mod .. " + E",      exec("thunar"),                { desc = "Files" })
b(mod .. " + B",      exec("helium-browser"),        { desc = "Browser" })

----------------------------------------------------------------- shell
b(mod .. " + V",      exec(qs .. "clipboard toggle"),     { desc = "Clipboard history" })
b(mod .. " + N",      exec(qs .. "notifications toggle"), { desc = "Notifications" })
b(mod .. " + SHIFT + N", exec(bin .. "kiri-nightlight toggle"), { desc = "Night light on / off" })
b(mod .. " + W",      exec(qs .. "wallpaper toggle"),     { desc = "Wallpapers" })
b(mod .. " + X",      exec(qs .. "power toggle"),         { desc = "Session menu" })
b(mod .. " + Escape", exec("loginctl lock-session"),      { desc = "Lock" })

---------------------------------------------------------------- windows
b(mod .. " + Q",               hl.dsp.window.close(),                            { desc = "Close window" })
b(mod .. " + SHIFT + Q",       hl.dsp.window.kill(),                             { desc = "Force-kill window (frozen apps)" })
b(mod .. " + F",               hl.dsp.window.fullscreen({ mode = "fullscreen" }), { desc = "Fullscreen" })
b(mod .. " + SHIFT + F",       hl.dsp.window.fullscreen({ mode = "maximized" }),  { desc = "Maximise" })
b(mod .. " + SHIFT + Space",   hl.dsp.window.float({ action = "toggle" }),        { desc = "Toggle floating" })
b(mod .. " + P",               hl.dsp.window.pin(),                               { desc = "Pin floating window" })
b(mod .. " + O",               hl.dsp.layout("togglesplit"),                      { desc = "Toggle split direction" })
b("ALT + Tab",                 hl.dsp.window.cycle_next(),                        { desc = "Cycle windows" })

local dirs = {
    { "left", "H", "l", -40, 0 }, { "right", "L", "r", 40, 0 },
    { "up",   "K", "u", 0, -40 }, { "down",  "J", "d", 0, 40 },
}
for _, d in ipairs(dirs) do
    local arrow, vim, dir, dx, dy = d[1], d[2], d[3], d[4], d[5]
    for _, key in ipairs({ arrow, vim }) do
        b(mod .. " + " .. key,             hl.dsp.focus({ direction = dir }))
        b(mod .. " + SHIFT + " .. key,     hl.dsp.window.move({ direction = dir }))
        b(mod .. " + CTRL + " .. key,      hl.dsp.window.resize({ x = dx, y = dy, relative = true }), { repeating = true })
    end
end

-- Mouse: SUPER + drag moves, SUPER + right-drag resizes
b(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
b(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

------------------------------------------------------------- workspaces
for i = 1, 4 do
    b(mod .. " + " .. i,             hl.dsp.focus({ workspace = i }))
    b(mod .. " + SHIFT + " .. i,     hl.dsp.window.move({ workspace = i }))
end
-- Super + scroll: one workspace per wheel notch, stopping at 1 and 4 (no wrap-around,
-- so a fast spin lands on an end instead of cycling). Needs binds.scroll_event_delay = 0.
local function scroll_ws(d)
    return function()
        local w  = hl.get_active_workspace()
        local id = (w and w.id) or 1
        local to = math.max(1, math.min(4, id + d))
        -- the guard matters: workspace_back_and_forth would bounce focusing the current one
        if to ~= id then hl.dispatch(hl.dsp.focus({ workspace = to })) end
    end
end
b(mod .. " + mouse_down", scroll_ws(1),  { desc = "Next workspace" })
b(mod .. " + mouse_up",   scroll_ws(-1), { desc = "Previous workspace" })
b(mod .. " + S",          hl.dsp.workspace.toggle_special("scratch"),          { desc = "Scratchpad" })
b(mod .. " + ALT + S",    hl.dsp.window.move({ workspace = "special:scratch" }), { desc = "Send to scratchpad" })

------------------------------------------------------- capture
b(mod .. " + SHIFT + S",   exec(bin .. "kiri-screenshot"),         { desc = "Screenshot region → file + clipboard" })
b(mod .. " + SHIFT + R",   exec(bin .. "kiri-record toggle"),      { desc = "Start / stop recording" })

---------------------------------------------------------- media keys
local L = { locked = true }
local LR = { locked = true, repeating = true }
b("XF86AudioRaiseVolume", exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), LR)
b("XF86AudioLowerVolume", exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      LR)
b("XF86AudioMute",        exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     L)
b("XF86AudioMicMute",     exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   L)
b("XF86AudioPlay",        exec("playerctl play-pause"), L)
b("XF86AudioPause",       exec("playerctl play-pause"), L)
b("XF86AudioNext",        exec("playerctl next"),       L)
b("XF86AudioPrev",        exec("playerctl previous"),   L)
b("XF86AudioStop",        exec("playerctl stop"),       L)

----------------------------------------------------------- recovery
-- Works even if the shell is down.
b(mod .. " + CTRL + SHIFT + E", hl.dsp.exit(),                                      { desc = "Exit Hyprland (emergency)" })
b(mod .. " + CTRL + R",         exec("systemctl --user restart kiri-shell.service"), { desc = "Restart shell" })
