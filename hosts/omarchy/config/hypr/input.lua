-- Overrides only kb_options of Omarchy's input defaults:
--   ctrl:nocaps      Caps Lock is Ctrl, as on the Mac.
--   compose:rctrl    Compose moves from Shift+Caps Lock to Right Ctrl
--                    (Right Alt stays free for Polish letters).
--   grp:alts_toggle  both Alt keys switch the layout; Omarchy's, kept because
--                    this list replaces Omarchy's.
hl.config({
  input = {
    kb_options = "ctrl:nocaps,compose:rctrl,grp:alts_toggle",
    natural_scroll = true,
    touchpad = {
      natural_scroll = true,
    },
  },
})
