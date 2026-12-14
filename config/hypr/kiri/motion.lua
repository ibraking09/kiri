-- Motion: one curve family, no overshoot.
-- Hyprland speed unit = 100 ms.
hl.curve("kiri",    { type = "bezier", points = { { 0.22, 1 }, { 0.36, 1 } } })
hl.curve("kiriOut", { type = "bezier", points = { { 0.4, 0 },  { 1, 1 } } })
hl.curve("lin",     { type = "bezier", points = { { 0, 0 },    { 1, 1 } } })

hl.config({ animations = { enabled = true, workspace_wraparound = false } })

local A = function(leaf, speed, curve, style)
    hl.animation({ leaf = leaf, enabled = true, speed = speed, bezier = curve, style = style })
end

A("global",           3.0, "kiri")
A("windowsIn",        2.2, "kiri",    "popin 94%")
A("windowsOut",       1.4, "kiriOut", "popin 96%")
A("windowsMove",      2.0, "kiri")
A("fadeIn",           2.2, "kiri")
A("fadeOut",          1.4, "kiriOut")
A("fadeSwitch",       3.0, "lin")
A("fadeShadow",       3.0, "lin")
A("fadeDim",          3.0, "lin")
A("border",           3.0, "lin")
A("layersIn",         1.8, "kiri",    "fade")
A("layersOut",        1.2, "kiriOut", "fade")
A("fadeLayersIn",     1.8, "kiri")
A("fadeLayersOut",    1.2, "kiriOut")
A("workspaces",       2.6, "kiri",    "slidefade 8%")
A("specialWorkspace", 2.4, "kiri",    "slidefadevert 8%")
hl.animation({ leaf = "borderangle", enabled = false })
