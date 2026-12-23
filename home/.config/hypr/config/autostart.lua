-- Auto-start config
-- if you dont use UWSM add your auto start programs here, otherwise use XDG autostart https://wiki.archlinux.org/title/XDG_Autostart

hl.on("hyprland.start", function ()
    -- bluetoothctl waits forever when there is no adapter (bluetoothd does not start)
    hl.exec_cmd("test -d /sys/class/bluetooth && timeout 10 /usr/bin/bluetoothctl power off")
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")
    hl.exec_cmd("noctalia")
    hl.exec_cmd("xhost +SI:localuser:root")
end)
