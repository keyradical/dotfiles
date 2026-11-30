#!/usr/bin/env bash
# Battery percentage, with a charging mark when on power. No battery: hidden.
batt="$(pmset -g batt)"
pct="$(grep -Eo '[0-9]+%' <<<"$batt" | head -1)"
if [[ -z "$pct" ]]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi
icon="󰁹"
grep -q 'AC Power' <<<"$batt" && icon="󰂄"
sketchybar --set "$NAME" drawing=on icon="$icon" label="$pct"
