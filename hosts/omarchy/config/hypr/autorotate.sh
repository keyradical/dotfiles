#!/bin/bash
# Follow the accelerometer: save the screen transform, then reload Hyprland so
# autorotate.lua applies it. Started by autorotate.lua. Needs iio-sensor-proxy.

command -v monitor-sensor >/dev/null || exit 0

state="$XDG_RUNTIME_DIR/hypr-autorotate"
exec 9>"$state.lock"
flock -n 9 || exit 0

# Line-buffered, or the pipe holds back orientation changes.
stdbuf -oL monitor-sensor --accel 9>&- | while read -r line; do
  [[ $line =~ orientation(:| changed:)\ ([a-z-]+) ]] || continue
  case "${BASH_REMATCH[2]}" in
    normal)    transform=0 ;;
    left-up)   transform=1 ;;
    bottom-up) transform=2 ;;
    right-up)  transform=3 ;;
    *) continue ;; # undefined: lying flat, keep the last orientation
  esac
  [[ $transform == "$(cat "$state" 2>/dev/null || echo 0)" ]] && continue
  echo "$transform" >"$state"
  hyprctl reload >/dev/null
done
