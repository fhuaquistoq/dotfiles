-- Hyprland default apps

TERMINAL     = "kitty"
FILE_MANAGER = "dolphin"
BROWSER      = "brave"
EDITOR       = "gnome-text-editor --new-window"
CALCULATOR   = "gnome-calculator"

-- Workspaces
NUM_WPM = 5 -- Number of workspaces per monitor (Max 10)

local path = os.getenv("HOME") .. "/.config/hypr/config/monitor-local.lua"
local file = io.open(path, "r")
if file then
    file:close()
    LOCAL_MONITOR = dofile(path)
end
