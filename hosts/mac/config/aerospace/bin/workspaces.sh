#!/bin/bash
# Per-monitor workspaces, as on Omarchy (default/hypr/monitor-workspaces.lua):
# each screen has its own workspaces 1-9. AeroSpace names workspaces for all
# screens at once, so the built-in screen owns 1-9 and an external screen owns
# 11-19. aerospace.toml pins each set to its screen; the bar shows both as 1-9.
#
#   workspaces.sh focus N         go to workspace N of the focused screen
#   workspaces.sh move N          move the focused window there and follow it
#   workspaces.sh to-monitor DIR  move the focused workspace to the screen in
#                                 DIR, under the same number when it is free
#   workspaces.sh fresh           move the focused window to the first empty
#                                 workspace of its screen
#   workspaces.sh reconcile       after a screen comes or goes (SketchyBar)
#
# AeroSpace cannot rename a workspace or move a pinned one, so to-monitor moves
# the windows into a workspace of the other screen.
#
# When a screen goes away, AeroSpace puts its workspaces on the screen that is
# left, where Cmd+N cannot reach them. reconcile moves their windows into free
# workspaces after that screen's own and remembers where each came from. When
# the screen comes back, the windows that are still there go home.

set -u
shopt -s nocasematch

STATE="$HOME/.local/state/aerospace/away"   # lines: window, workspace now, home workspace
LOCK="$STATE.lock"

# The number before a screen's workspaces: 0 for the built-in screen, 10 for
# any other. aerospace.toml pins them by the same rule.
base_of() { if [[ $1 == *built-in* ]]; then echo 0; else echo 10; fi; }

focused_base() { base_of "$(aerospace list-monitors --focused --format '%{monitor-name}')"; }

# The workspaces that have windows, as " 1 3 12 ".
busy() { echo " $(aerospace list-workspaces --monitor all --empty no | tr '\n' ' ')"; }

# The first workspace of the set after BASE with no windows, from slot FROM
# up, then from slot 1. Nothing when all nine have windows.
free_ws() {
  local base=$1 from=$2 busy=$3 slot
  for (( slot = from; slot <= 9; slot++ )); do
    [[ $busy == *" $((base + slot)) "* ]] || { echo $((base + slot)); return; }
  done
  for (( slot = 1; slot < from && slot <= 9; slot++ )); do
    [[ $busy == *" $((base + slot)) "* ]] || { echo $((base + slot)); return; }
  done
}

# The highest slot with windows in the set after BASE, or 0.
top_slot() {
  local base=$1 busy=$2 slot top=0
  for slot in 1 2 3 4 5 6 7 8 9; do
    [[ $busy == *" $((base + slot)) "* ]] && top=$slot
  done
  echo $top
}

reconcile() {
  sleep 1   # let AeroSpace take in the screen change first
  # One run at a time: one plug sends several display_change events.
  local tries=0
  mkdir -p "${STATE%/*}"
  until mkdir "$LOCK" 2>/dev/null; do
    (( ++tries > 50 )) && break   # a lock left by a run that was killed
    sleep 0.2
  done
  trap 'rmdir "$LOCK" 2>/dev/null' EXIT

  # display_change also comes when focus moves to another screen; then the
  # screens are the same as at the last run, and there is nothing to do.
  local monitors internal=0 external=0 monitor
  monitors=$(aerospace list-monitors --format '%{monitor-name}')
  [[ $monitors == "$(cat "$STATE.screens" 2>/dev/null)" ]] && return 0
  echo "$monitors" > "$STATE.screens"
  while read -r monitor; do
    if [[ $monitor == *built-in* ]]; then internal=1; else external=1; fi
  done <<< "$monitors"

  local windows window into home
  windows=$'\n'"$(aerospace list-windows --all --format '%{window-id} %{workspace}')"$'\n'

  if (( internal && external )); then
    # Both screens: the windows still where reconcile put them go home.
    [ -s "$STATE" ] || return 0
    while read -r window into home; do
      [[ $windows == *$'\n'"$window $into"$'\n'* ]] &&
        aerospace move-node-to-workspace --window-id "$window" "$home"
    done < "$STATE"
    rm -f "$STATE"
    return 0
  fi

  # One screen: each workspace of the other screen goes into a free one here,
  # after the ones with windows. With all nine taken, the rest stay as they are.
  local here=10 away=0 busy slot target
  (( internal )) && here=0 away=10
  busy=$(busy)
  for slot in 1 2 3 4 5 6 7 8 9; do
    home=$((away + slot))
    [[ $windows == *" $home"$'\n'* ]] || continue
    target=$(free_ws "$here" $(( $(top_slot "$here" "$busy") + 1 )) "$busy")
    [ -n "$target" ] || break
    for window in $(awk -v ws="$home" '$2 == ws { print $1 }' <<< "$windows"); do
      aerospace move-node-to-workspace --window-id "$window" "$target"
      echo "$window $target $home" >> "$STATE"
    done
    busy+="$target "
  done
}

case "${1:-}" in
  focus)
    aerospace workspace $(( $(focused_base) + $2 )) ;;
  move)
    aerospace move-node-to-workspace --focus-follows-window $(( $(focused_base) + $2 )) ;;
  fresh)
    monitor=$(aerospace list-windows --focused --format '%{monitor-name}')
    [ -n "$monitor" ] || exit 0
    target=$(free_ws "$(base_of "$monitor")" 1 "$(busy)")
    [ -n "$target" ] && aerospace move-node-to-workspace "$target" ;;
  to-monitor)
    source=$(aerospace list-workspaces --focused)
    windows=$(aerospace list-windows --workspace focused --format '%{window-id}')
    [ -n "$windows" ] || exit 0
    aerospace focus-monitor "$2" 2>/dev/null || exit 0
    slot=$(( source % 10 ))
    target=$(free_ws "$(focused_base)" $(( slot ? slot : 1 )) "$(busy)")
    if [ -z "$target" ]; then   # all nine there have windows
      aerospace workspace "$source"
      exit 0
    fi
    for window in $windows; do
      aerospace move-node-to-workspace --window-id "$window" "$target"
    done
    aerospace workspace "$target" 2>/dev/null ;;   # often focused already
  reconcile)
    reconcile ;;
  *)
    echo "usage: ${0##*/} focus N | move N | to-monitor DIR | fresh | reconcile" >&2
    exit 2 ;;
esac

# Moving windows does not tell the bar; a workspace change does.
sketchybar --trigger aerospace_workspace_change
