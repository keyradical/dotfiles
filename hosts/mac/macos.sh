#!/bin/bash
# macOS system settings
# Run by hand: hosts/mac/macos.sh (./install does not run it).
# Some changes require logout or restart to take effect.

set -e

echo "Applying macOS settings..."

# ====================
# Mission Control
# ====================

# Disable the Mission Control "Switch to Desktop N" shortcuts (ctrl+1/2/3/...).
# AeroSpace manages the workspaces, so macOS Spaces shortcuts are not needed.
for key in 118 119 120 121 122 123 124 125 126 127; do
    defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$key" '{ enabled = 0; value = { parameters = (0, 0, 0); type = standard; }; }'
done

# Disable "Displays have separate Spaces" (recommended for AeroSpace)
defaults write com.apple.spaces spans-displays -bool true

# ====================
# Keyboard shortcuts (Omarchy-style keys; AeroSpace uses Cmd as SUPER)
# ====================

set_hotkey() {  # id, enabled (true|false), ascii, keycode, modifier mask
    defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$1" \
        "<dict><key>enabled</key><$2/><key>value</key><dict><key>parameters</key><array><integer>$3</integer><integer>$4</integer><integer>$5</integer></array><key>type</key><string>standard</string></dict></dict>"
}

# Language: Cmd+I (Omarchy SUPER+I), so Ctrl+Space is free for the tmux prefix.
# System Settings refuses to record Cmd+I here, so set it directly.
set_hotkey 60 true 105 34 1048576

# Screenshots: Cmd+Shift+3/4/5 belong to AeroSpace (move window to workspace).
set_hotkey 28 false 51 20 1179648        # screen to file: off
set_hotkey 29 false 51 20 1441792        # screen to clipboard: off
set_hotkey 30 true 99 8 1835008          # area to file: Cmd+Ctrl+Option+C (Omarchy SUPER+Ctrl+Alt+C)
set_hotkey 31 true 65535 105 8388608     # area to clipboard: Print Screen (F13) on a PC keyboard
set_hotkey 184 true 99 8 1310720         # screenshot and recording options: Cmd+Ctrl+C (Omarchy capture menu)

# Apply the shortcuts without a logout.
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u

echo "Done. Some changes may require logout or restart."
