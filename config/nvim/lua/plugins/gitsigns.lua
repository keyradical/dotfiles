return {
  "lewis6991/gitsigns.nvim",
  event = "BufReadPost",
  opts = {
    current_line_blame = true,
    current_line_blame_opts = {
      delay = 300,
      virt_text_pos = "eol",
    },
    current_line_blame_formatter = "<author>, <author_time:%R> - <summary>",
  },
  keys = {
    -- Persistent whole-buffer inline diff: the removed lines for EVERY hunk as
    -- virtual lines, plus the added/changed lines highlighted in place. Unlike
    -- <leader>ghp (preview_hunk_inline) it covers the whole buffer and stays up
    -- while you scroll and edit.
    --
    -- Both halves are needed. show_deleted supplies the removed lines, which are
    -- not in the buffer at all; linehl highlights the added ones, which are
    -- already there as real text and otherwise only get a sign in the gutter.
    --
    -- Neither toggle_deleted nor toggle_linehl redraws (toggle_word_diff is the
    -- odd one out that does), so nothing appears until something else refreshes
    -- the buffer — hence the explicit refresh(). toggle_deleted is marked
    -- deprecated upstream in favour of preview_hunk_inline(), which does not do
    -- the same thing; if a future gitsigns drops it, set `show_deleted` and
    -- `linehl` in opts instead.
    --
    -- Both flags are global, not per-buffer: this turns the view on everywhere.
    { "<leader>ghx", function()
      local gs = require("gitsigns")
      local on = gs.toggle_deleted()  -- inverts, returns the new value
      gs.toggle_linehl(on)            -- keep the two in step
      gs.refresh()
      vim.notify("Inline diff " .. (on and "on" or "off"), vim.log.levels.INFO)
    end, desc = "Toggle inline diff (added + removed, all hunks)" },

    { "<leader>gb", function() require("gitsigns").blame_line({ full = true }) end, desc = "Git blame (full)" },

    -- "Who had this line before my changes?" Blames the HEAD version of the
    -- line under the cursor, even though that line carries uncommitted edits.
    -- gitsigns' blame_line() can't do this: for any line inside a hunk it never
    -- consults git at all, it synthesises a "Not Committed Yet" entry
    -- (sha = 0^40 -- the same zero-sha the two mappings below guard against).
    --
    -- How: (1) map cursor lnum -> HEAD lnum by walking the hunk headers of
    -- `git diff -U0 HEAD` (diffing against HEAD, not the index, so staged
    -- edits count as "mine" too). Hunks above the cursor shift the number by
    -- their net (old_count - new_count); the hunk containing the cursor maps
    -- positionally, clamped to the old range; old_count == 0 means the line
    -- is a pure insertion. The `math.max(bc, 1)` handles zero-count hunks: a
    -- deletion `@@ -9 +10,0 @@` sits *after* new line 10, so its shift
    -- applies from line 11 on, not 10 (and a top-of-file deletion is
    -- `@@ -1 +0,0 @@`). (2) blame only that line with
    -- `git blame -L old,old HEAD -- file`; naming the revision means git
    -- never looks at the working tree, so my changes are invisible to it.
    -- The :update first is required because git reads the file on disk, not
    -- the buffer; on a modified buffer that triggers the usual save
    -- (format-on-save included).
    { "<leader>gw", function()
      local file = vim.api.nvim_buf_get_name(0)
      if file == "" then
        return
      end
      vim.cmd.update()
      local cwd = vim.fn.fnamemodify(file, ":h")
      local lnum = vim.api.nvim_win_get_cursor(0)[1]

      local old = lnum
      local diff = vim.system({ "git", "diff", "-U0", "HEAD", "--", file },
        { text = true, cwd = cwd }):wait()
      for a, ac, b, bc in (diff.stdout or ""):gmatch("@@ %-(%d+),?(%d*) %+(%d+),?(%d*) @@") do
        a, b = tonumber(a), tonumber(b)
        ac = (ac ~= "" and tonumber(ac) or 1)
        bc = (bc ~= "" and tonumber(bc) or 1)
        if lnum >= b and lnum < b + bc then -- cursor inside this hunk's new range
          if ac == 0 then
            vim.notify("Line added by you - no previous version in HEAD", vim.log.levels.WARN)
            return
          end
          old = a + math.min(lnum - b, ac - 1)
          break
        elseif b + math.max(bc, 1) <= lnum then -- hunk ends above the cursor
          old = old + (ac - bc)
        end
      end

      local blame = vim.system({
        "git",
        "blame",
        "-L", ("%d,%d"):format(old, old),
        "--date=short",
        "HEAD",
        "--",
        file,
      }, { text = true, cwd = cwd }):wait()
      if blame.code ~= 0 then
        vim.notify(vim.trim(blame.stderr or "git blame failed"), vim.log.levels.ERROR)
        return
      end
      vim.notify(vim.trim(blame.stdout or ""), vim.log.levels.INFO)
    end, desc = "Blame line at HEAD (who had it before my changes)" },

    { "<leader>go", function()
      local blame = vim.b.gitsigns_blame_line_dict
      if blame and blame.sha and blame.sha ~= string.rep("0", 40) then
        vim.fn.jobstart({ "gh", "browse", blame.sha }, { detach = true })
      end
    end, desc = "Open commit in browser" },
    { "<leader>gp", function()
      local blame = vim.b.gitsigns_blame_line_dict
      if not (blame and blame.sha and blame.sha ~= string.rep("0", 40)) then
        vim.notify("No commit found for this line", vim.log.levels.WARN)
        return
      end
      local sha = blame.sha
      local cwd = vim.fn.expand("%:p:h")
      vim.system(
        { "gh", "api", "repos/{owner}/{repo}/commits/" .. sha .. "/pulls",
          "--jq", ".[0].html_url" },
        { text = true, cwd = cwd },
        function(out)
          local url = (out.stdout or ""):gsub("%s+", "")
          if url == "" then
            vim.schedule(function()
              vim.notify("No PR found for commit " .. sha:sub(1, 7),
                         vim.log.levels.WARN)
            end)
            return
          end
          vim.schedule(function() vim.ui.open(url) end)
        end
      )
    end, desc = "Open PR for current line in browser" },
  },
}
