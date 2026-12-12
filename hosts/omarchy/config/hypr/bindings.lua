-- Personal keybinding overrides, loaded after Omarchy's defaults.
-- See every binding: omarchy menu keybindings --print

-- SUPER+Return goes back to the terminal focused last and starts one only when
-- none is open. SUPER+Alt+Return always starts a new one, in the focused
-- terminal's folder (it replaces Omarchy's "terminal with tmux" key; type t).
o.rebind("SUPER + RETURN", "Terminal", "omarchy-hyprland-focus-app '^kitty$' || omarchy-launch-terminal")
o.rebind("SUPER + ALT + RETURN", "New terminal", o.launch_terminal())

-- The browser keys go back to the open browser too, as on the Mac.
o.rebind("SUPER + SHIFT + RETURN", "Browser", os.getenv("HOME") .. "/.config/hypr/browser-focus.sh")
o.rebind("SUPER + SHIFT + B", "Browser", os.getenv("HOME") .. "/.config/hypr/browser-focus.sh")
