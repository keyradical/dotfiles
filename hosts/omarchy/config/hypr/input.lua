-- Omarchy user override for input (replaces ~/.config/hypr/input.lua, which
-- Omarchy seeds with commented examples). Omarchy's defaults stay in
-- /usr/share/omarchy/default/hypr/input.lua; only kb_options changes here.
--
-- ctrl:nocaps     Caps Lock is Ctrl, as on the work Mac.
-- compose:rctrl   Compose moves from Omarchy's Shift+Caps Lock to Right Ctrl.
--                 Right Alt (AltGr) stays free for Polish letters.
-- grp:alts_toggle Omarchy adds it when there are two or more layouts: both Alt
--                 keys switch the layout. Kept, because this list replaces
--                 Omarchy's kb_options.
hl.config({
  input = {
    kb_options = "ctrl:nocaps,compose:rctrl,grp:alts_toggle",
  },
})
