if not LOCAL_MONITOR then
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
    return
end

local file = io.open(os.getenv("HOME") .. "/.local/state/hypr/monitor-mode", "r")
local mode = file and file:read("*l") or LOCAL_MONITOR.default
if file then
    file:close()
end

hl.monitor({ output = LOCAL_MONITOR.output, mode = LOCAL_MONITOR.mode, position = "0x0", scale = 1 })
if mode == "mirror" then
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1, mirror = LOCAL_MONITOR.output })
else
    hl.monitor({ output = "", mode = "preferred", position = "auto-right", scale = "auto" })
end
