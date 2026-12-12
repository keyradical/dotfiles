-- Overrides only kb_options of Omarchy's input defaults:
--   ctrl:nocaps      Caps Lock is Ctrl, as on the Mac.
--   compose:rctrl    Compose moves from Shift+Caps Lock to Right Ctrl
--                    (Right Alt stays free for Polish letters).
-- Do not add grp:alts_toggle: it makes Right Alt a plain Alt in every layout, so
-- the Polish letters stop working. Super+I switches the layout.
hl.config({
  input = {
    kb_options = "ctrl:nocaps,compose:rctrl",
    natural_scroll = true,
    touchpad = {
      natural_scroll = true,
    },
  },
})

-- Omarchy binds Right Alt to push-to-talk dictation when a dictation app is
-- installed. Bindings follow the first layout (US), so it would also take Right
-- Alt from the Polish letters. Alt+Space still toggles dictation.
hl.unbind("ALT + Alt_R")
