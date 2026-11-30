#!/usr/bin/env bash
# One workspace item. $1 is the workspace; AeroSpace passes FOCUSED_WORKSPACE.
sid="$1"
focused="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused)}"
count="$(aerospace list-windows --workspace "$sid" --count 2>/dev/null || echo 0)"

if [[ "$sid" == "$focused" ]]; then
  sketchybar --set "$NAME" drawing=on background.drawing=on label.color=0xff1a1b26
elif (( sid > 5 && count == 0 )); then
  sketchybar --set "$NAME" drawing=off
elif (( count == 0 )); then
  sketchybar --set "$NAME" drawing=on background.drawing=off label.color=0xff565f89
else
  sketchybar --set "$NAME" drawing=on background.drawing=off label.color=0xffa9b1d6
fi
