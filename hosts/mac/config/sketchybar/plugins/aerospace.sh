#!/usr/bin/env bash
# Updates all workspace numbers in one pass. Each number shows only on the
# screen that holds its workspace, as on Omarchy: 1-5 always, 6-9 when they
# have windows; the focused one highlighted, one visible on another screen in
# blue. AeroSpace passes FOCUSED_WORKSPACE with its event.
focused="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused)}"
nonempty=" $(aerospace list-workspaces --monitor all --empty no | tr '\n' ' ') "
visible=" $(aerospace list-workspaces --monitor all --visible | tr '\n' ' ') "
# workspace -> SketchyBar display (AeroSpace's NSScreen index is the same number)
while read -r ws screen; do
  [[ $ws =~ ^[1-9]$ ]] && eval "screen_$ws=$screen"
done < <(aerospace list-workspaces --all --format '%{workspace} %{monitor-appkit-nsscreen-screens-id}')

args=()
for ws in 1 2 3 4 5 6 7 8 9; do
  screen_var="screen_$ws"
  set_ws=(--set "space.$ws" display="${!screen_var:-1}")
  if [[ "$ws" == "$focused" ]]; then
    args+=("${set_ws[@]}" drawing=on background.drawing=on label.color=0xff1a1b26)
  elif [[ "$visible" == *" $ws "* ]]; then
    args+=("${set_ws[@]}" drawing=on background.drawing=off label.color=0xff7aa2f7)
  elif [[ "$nonempty" == *" $ws "* ]]; then
    args+=("${set_ws[@]}" drawing=on background.drawing=off label.color=0xffc0caf5)
  elif (( ws <= 5 )); then
    args+=("${set_ws[@]}" drawing=on background.drawing=off label.color=0xff565f89)
  else
    args+=(--set "space.$ws" drawing=off)
  fi
done
sketchybar "${args[@]}"
