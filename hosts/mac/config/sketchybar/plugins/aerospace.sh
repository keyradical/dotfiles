#!/usr/bin/env bash
# Updates all workspace numbers in one pass: one AeroSpace query, one SketchyBar
# call. Running a script per number (9 AeroSpace calls) made the bar lag behind
# a workspace switch. AeroSpace passes FOCUSED_WORKSPACE with its event.
focused="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused)}"
nonempty=" $(aerospace list-workspaces --monitor all --empty no | tr '\n' ' ') "

args=()
for sid in 1 2 3 4 5 6 7 8 9; do
  if [[ "$sid" == "$focused" ]]; then
    args+=(--set "space.$sid" drawing=on background.drawing=on label.color=0xff1a1b26)
  elif [[ "$nonempty" == *" $sid "* ]]; then
    args+=(--set "space.$sid" drawing=on background.drawing=off label.color=0xffc0caf5)
  elif (( sid <= 5 )); then
    args+=(--set "space.$sid" drawing=on background.drawing=off label.color=0xff565f89)
  else
    args+=(--set "space.$sid" drawing=off)
  fi
done
sketchybar "${args[@]}"
