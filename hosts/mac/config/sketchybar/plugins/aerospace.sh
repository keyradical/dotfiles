#!/usr/bin/env bash
# Updates all workspace numbers in one pass. Each screen shows its own
# workspaces as 1-9, as on Omarchy: 1-9 on the built-in screen, 11-19 on an
# external one (aerospace/bin/workspaces.sh). 1-5 always show, 6-9 when they
# have windows; the focused one highlighted, one visible on another screen in
# blue. A workspace on the other screen's set shows its full number.
# AeroSpace passes FOCUSED_WORKSPACE with its event.
shopt -s nocasematch
focused="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused)}"
nonempty=" $(aerospace list-workspaces --monitor all --empty no | tr '\n' ' ') "
visible=" $(aerospace list-workspaces --monitor all --visible | tr '\n' ' ') "

args=()
shown=" "
# AeroSpace's NSScreen index is SketchyBar's display number.
while IFS='|' read -r ws screen monitor; do
  [[ $ws =~ ^1?[1-9]$ ]] || continue
  shown+="$ws "
  slot=$(( ws % 10 ))
  if [[ $monitor == *built-in* ]]; then own=$(( ws < 10 )); else own=$(( ws > 10 )); fi
  label=$slot
  (( own )) || label=$ws
  set_ws=(--set "space.$ws" display="$screen" label="$label")
  if [[ "$ws" == "$focused" ]]; then
    args+=("${set_ws[@]}" drawing=on background.drawing=on label.color=0xff1a1b26)
  elif [[ "$visible" == *" $ws "* ]]; then
    args+=("${set_ws[@]}" drawing=on background.drawing=off label.color=0xff7aa2f7)
  elif [[ "$nonempty" == *" $ws "* ]]; then
    args+=("${set_ws[@]}" drawing=on background.drawing=off label.color=0xffc0caf5)
  elif (( own && slot <= 5 )); then
    args+=("${set_ws[@]}" drawing=on background.drawing=off label.color=0xff565f89)
  else
    args+=(--set "space.$ws" drawing=off)
  fi
done < <(aerospace list-workspaces --all --format '%{workspace}|%{monitor-appkit-nsscreen-screens-id}|%{monitor-name}')

for ws in 1 2 3 4 5 6 7 8 9 11 12 13 14 15 16 17 18 19; do
  [[ $shown == *" $ws "* ]] || args+=(--set "space.$ws" drawing=off)
done
sketchybar "${args[@]}"
