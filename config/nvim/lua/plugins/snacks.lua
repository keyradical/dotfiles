return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        layout = {
          -- Use a vertical layout with preview below
          preset = "vertical",
        },
        -- Always case-insensitive, never smart-case. Smartcase means one
        -- uppercase letter anywhere in the query silently turns the whole
        -- search case-sensitive, which is invisible until a match you expected
        -- is missing.
        --
        -- It takes two settings because two different things do the matching.
        -- The matcher filters the candidate list in the editor -- file names
        -- under <leader><space>, buffer lines, symbols, and grep hits once
        -- they arrive. ripgrep does the actual searching for the live greps,
        -- and snacks hardcodes --smart-case into its argv, so that has to be
        -- overridden per source. --ignore-case is appended after it, which is
        -- what makes it win: rg honours whichever case flag comes last.
        matcher = { smartcase = false },
        sources = {
          explorer = {
            hidden = true, -- Show hidden files (dotfiles)
          },
          -- The three grep sources each carry their own args and do not
          -- inherit from `grep`, so each needs the flag. grep_word's
          -- --word-regexp is restated deliberately: these tables are merged
          -- key by key, not concatenated, so setting args here without it
          -- would drop whole-word matching from <leader>sw.
          grep = { args = { "--ignore-case" } },
          grep_buffers = { args = { "--ignore-case" } },
          grep_word = { args = { "--word-regexp", "--ignore-case" } },
        },
      },
      scope = { enabled = false }, -- Disable scope to avoid conflicts with diffview
      indent = { enabled = false }, -- Disable indent guides to avoid window conflicts
    },
  },
}
