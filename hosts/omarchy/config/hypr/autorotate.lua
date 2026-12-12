-- Rotate the laptop screen, touch and pen with the accelerometer.
-- autorotate.sh writes the transform to a file and reloads Hyprland. Reading it
-- here keeps the rotation when something else reloads the config.

-- Only on the ROG Flow X13. Other Omarchy machines link this file too, but it
-- does nothing there.
local dmi = io.open("/sys/class/dmi/id/product_name")
local product = dmi and dmi:read("l") or ""
if dmi then dmi:close() end
if not product:find("GV301QE", 1, true) then return end

local output = "eDP-1"

o.launch_on_start(os.getenv("HOME") .. "/.config/hypr/autorotate.sh")

local file = io.open((os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/hypr-autorotate")
local transform = file and tonumber(file:read("l")) or 0
if file then file:close() end

-- Upright needs no rule: monitors.lua applies unchanged.
if transform ~= 0 then
  local monitor = hl.get_monitor(output)
  hl.monitor({
    output = output,
    mode = "preferred",
    position = "auto",
    scale = monitor and monitor.scale or "auto",
    transform = transform,
  })
end

-- Touch and pen do not follow the monitor transform by themselves.
hl.config({
  input = {
    touchdevice = { output = output, transform = transform },
    tablet = { output = output, transform = transform },
  },
})
