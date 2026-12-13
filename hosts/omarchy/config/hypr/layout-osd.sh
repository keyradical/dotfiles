#!/bin/bash
# Show the keyboard layout on screen when it changes. The bar label says "en"
# for both US and UK English. Started by autostart.lua.

exec 9>"$XDG_RUNTIME_DIR/hypr-layout-osd.lock"
flock -n 9 || exit 0

# A switch sends one event per keyboard, so show each new layout only once.
last=""
while IFS= read -r event; do
  [[ $event == "activelayout>>"* ]] || continue
  # fcitx5's virtual keyboard announces US whenever a text window gets focus.
  [[ $event == "activelayout>>hl-virtual-keyboard"* ]] && continue
  layout="${event#*,}" # "keyboard name,English (US)"
  [[ $layout == "$last" ]] && continue
  last="$layout"
  omarchy-osd -i keyboard -m "$layout" 9>&-
done < <(socat -U - "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" 9>&-)
