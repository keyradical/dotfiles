return {
  "nvim-treesitter/nvim-treesitter-context",
  opts = {
    max_lines = 3,
    -- One line per scope, not the whole header.
    --
    -- The default is 20, which is fine for languages whose signatures fit on a
    -- line. Mojo's do not: `struct LayoutTensor[` runs 20 lines of parameters
    -- before its body starts, so at the default a single struct fills the
    -- entire 3-line budget with parameter names and the enclosing function and
    -- branch never appear. Collapsed to one line each, the same 3 lines carry
    -- three real scopes.
    --
    -- Mojo's context query is vendored at queries/mojo/context.scm; the plugin
    -- ships none.
    multiline_threshold = 1,
  },
}
