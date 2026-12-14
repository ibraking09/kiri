-- 霧 KIRI — Hyprland 0.57 (Lua) entry point.
-- Each concern lives in its own module under ./kiri/.
-- Syntax reference: /usr/share/hypr/stubs/hl.meta.lua
-- Validate before reloading:  hyprland --verify-config -c ~/.config/hypr/hyprland.lua

require("kiri.env")        -- environment variables (from ~/.config/kiri/env.conf)
require("kiri.monitors")   -- outputs
require("kiri.input")      -- keyboard / mouse
require("kiri.look")       -- gaps, borders, glass, shadows
require("kiri.motion")     -- curves and animations
require("kiri.rules")      -- window, layer and workspace rules
require("kiri.binds")      -- keybindings
require("kiri.autostart")  -- session start hooks
