#!/bin/bash
#
# Claude Code Notification hook. Wired up in config/claude/settings.json.
read -r json

command -v jq >/dev/null 2>&1 || exit 0

eval "$(echo "$json" | jq -r '@sh "message=\(.message // "Waiting for input") type=\(.notification_type // "") cwd=\(.cwd // "")"')"
cwd="${cwd##*/}"

body="$message ($type) [$cwd]"

osascript -e "display notification \"$body\" with title \"Claude Code\"" &

exit 0
