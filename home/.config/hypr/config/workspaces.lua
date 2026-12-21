-- Workspace rules wiki https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- 5 fixed workspaces, always visible in the bar. Not pinned to a monitor so they
-- follow whichever output is active (mirror or extended).
for i = 1, NUM_WPM do
    hl.workspace_rule({ workspace = tostring(i), persistent = true, default = (i == 1) })
end
