#!/bin/bash
# Go back to the browser window focused last; start the browser when none is
# open (bindings.lua). The window class comes from the default browser's
# desktop entry, as in omarchy-launch-browser: StartupWMClass, else a guess
# from the program name.

entry=$(omarchy-cmd-default-browser)
class="" program=""
IFS=: read -ra dirs <<<"${XDG_DATA_HOME:-$HOME/.local/share}:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
for dir in "${dirs[@]}"; do
  file="$dir/applications/$entry"
  [[ -f $file ]] || continue
  class=$(sed -n 's/^StartupWMClass=//p' "$file" | head -n1)
  program=$(sed -n 's/^Exec=\([^ ]*\).*/\1/p' "$file" | head -n1)
  break
done

{ [[ -n $class ]] && omarchy-hyprland-focus-app "^$class$"; } ||
  { [[ -n $program ]] && omarchy-hyprland-focus-app "^$(basename "$program" -stable).*$"; } ||
  exec omarchy-launch-browser
