hl.config({
    input = {
        kb_layout          = "us",
        numlock_by_default = true,
        follow_mouse       = 1,
        sensitivity        = 0,     -- libinput default; no acceleration changes
    },
    binds = {
        workspace_back_and_forth = true,  -- press the current workspace key to return
        allow_workspace_cycles   = true,
        scroll_event_delay       = 0,     -- default 300 ms swallowed fast Super + scroll; every notch counts
    },
    cursor = {
        hide_on_key_press = false,
        inactive_timeout  = 0,
    },
})
