-- Input configuration

hl.config({
    input = {
        -- sensitivity = -0.25,
        kb_layout = "latam,us", -- first one is active at login; Super+K or the bar button switches
        numlock_by_default = true,
        accel_profile = "flat",
        natural_scroll = false, -- mouse
        touchpad = {
            natural_scroll = true,
            tap_to_click = true,
            drag_lock = false,
            disable_while_typing = true,
            clickfinger_behavior = true, -- 1/2/3 finger click = left/right/middle
        },
    },
    -- Uncomment the section below to enable software cursors; this can help with cursor display or behavior issues
    -- cursor = {
    --     no_hardware_cursors = 1,
    -- },
})

-- Gestures
-- 2 fingers: scroll + pinch-zoom + back/forward swipe are handled natively by libinput and
--            the apps themselves (browsers, etc.) through the Wayland pointer-gestures protocol.
-- 3 fingers: left/right = browser history back/forward (workspace switch outside browsers)
--            up = fullscreen, down = close window
-- 4 fingers: left/right = live workspace swipe, up = toggle floating, down = scratchpad


local browserClasses = { "firefox", "brave", "chrom", "zen", "librewolf", "vivaldi" }

local function isBrowser(w)
    if not (w and w.class) then return false end
    local c = w.class:lower()
    for _, b in ipairs(browserClasses) do
        if c:find(b, 1, true) then return true end
    end
    return false
end

local function swipe(key, wsDir)
    return function()
        if isBrowser(hl.get_active_window()) then
            hl.dispatch(hl.dsp.send_shortcut({ mods = "ALT", key = key }))
        else
            hl.dispatch(hl.dsp.focus({ workspace = wsDir }))
        end
    end
end

hl.gesture({ fingers = 3, direction = "left",  action = swipe("Right", "m+1") })
hl.gesture({ fingers = 3, direction = "right", action = swipe("Left",  "m-1") })
hl.gesture({ fingers = 3, direction = "up",    action = "fullscreen" })
hl.gesture({ fingers = 3, direction = "down",  action = "close" })

hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 4, direction = "up",         action = "float" })
hl.gesture({ fingers = 4, direction = "down",       action = function() hl.dispatch(hl.dsp.workspace.toggle_special()) end })
