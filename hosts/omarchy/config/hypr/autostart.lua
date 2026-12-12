-- Extra autostart processes.
-- o.launch_on_start("my-service")

require("hypr.autorotate")

-- Show the keyboard layout on screen when it changes.
o.launch_on_start(os.getenv("HOME") .. "/.config/hypr/layout-osd.sh")
