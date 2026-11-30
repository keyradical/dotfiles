#!/usr/bin/env bash
# Output volume. volume_change passes the new value in $INFO.
vol="${INFO:-$(osascript -e 'output volume of (get volume settings)')}"
icon="󰕾"
[[ "$vol" == "0" || "$vol" == "missing value" ]] && icon="󰖁"
sketchybar --set "$NAME" icon="$icon" label="${vol}%"
