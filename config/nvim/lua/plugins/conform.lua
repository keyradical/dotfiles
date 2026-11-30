local formatters_by_ft = {
  cpp = { "clang-format" },
  c = { "clang-format" },
  cc = { "clang-format" },
  cxx = { "clang-format" },
  h = { "clang-format" },
  hpp = { "clang-format" },
  python = { "ruff_organize_imports", "ruff_format" },
}

-- Mojo comes per project (pixi or uv), so `mojo` is on PATH only when nvim
-- starts inside that project's environment. Register the formatter only then:
-- otherwise conform warns "Formatters unavailable for mojo file" on save.
if vim.fn.executable("mojo") == 1 then
  formatters_by_ft.mojo = { "mojo-format" }
end

return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = formatters_by_ft,
      formatters = {
        ["mojo-format"] = {
          command = "mojo",
          args = { "format", "$FILENAME" },
          stdin = false,
        },
      },
    },
  },
}
