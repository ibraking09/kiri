-- LG ULTRAGEAR 27" 1440p — full refresh, no scaling.
hl.monitor({
    output   = "DP-1",
    mode     = "2560x1440@164.96",
    position = "0x0",
    scale    = 1,
})

-- Anything else that gets plugged in: sensible defaults, placed to the right.
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})
