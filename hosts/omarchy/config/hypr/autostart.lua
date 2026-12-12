-- Extra autostart processes.
-- o.launch_on_start("my-service")

require("hypr.autorotate")

-- Show the keyboard layout on screen when it changes.
o.launch_on_start(os.getenv("HOME") .. "/.config/hypr/layout-osd.sh")

-- Not an autostart, but kept here so monitors.lua stays Omarchy's: scale up the
-- BenQ, on whichever machine and port it is plugged in.
hl.monitor({ output = "desc:BNQ BenQ RD320UA", mode = "preferred", position = "auto", scale = 1.25 })
