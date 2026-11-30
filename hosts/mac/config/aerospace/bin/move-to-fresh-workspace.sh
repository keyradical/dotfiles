#!/bin/bash
# Move the focused window to an existing empty workspace on the same
# monitor, or — if none exists — to a brand-new workspace on the same
# monitor.
#
# AeroSpace creates new workspaces on the *main* monitor, so after
# moving to a freshly created workspace we drag it back to the monitor
# the window came from.

set -u

# Monitor of the focused window (no focused window -> nothing to move)
MON=$(aerospace list-windows --focused --format '%{monitor-id}')
if [ -z "$MON" ]; then
    exit 0
fi

# 1. Prefer an existing empty workspace on this monitor
TARGET=$(aerospace list-workspaces --monitor "$MON" --empty --format '%{workspace}' | head -n 1)

CREATED=0
if [ -z "$TARGET" ]; then
    # 2. No empty workspace here: create the lowest unused numbered workspace
    ALL=$(aerospace list-workspaces --all --format '%{workspace}')
    TARGET=1
    while printf '%s\n' "$ALL" | grep -qx "$TARGET"; do
        TARGET=$((TARGET + 1))
    done
    CREATED=1
fi

# Move the focused window (focus follows the window, same as the
# ctrl-alt-shift-<n> bindings)
aerospace move-node-to-workspace "$TARGET"

# New workspaces spawn on the main monitor — move it to where the window was
if [ "$CREATED" = 1 ]; then
    aerospace move-workspace-to-monitor --workspace "$TARGET" "$MON"
fi
