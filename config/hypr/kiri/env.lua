-- Environment: parsed from the shared env file so Hyprland and systemd user
-- services (environment.d) always agree.
local path = os.getenv("HOME") .. "/.config/kiri/env.conf"
local f = io.open(path, "r")
if f then
    for line in f:lines() do
        local key, value = line:match("^%s*([%w_]+)=(.*)$")
        if key then
            hl.env(key, value)
        end
    end
    f:close()
else
    hl.notification.create({ text = "kiri: missing " .. path, timeout = 8000 })
end
