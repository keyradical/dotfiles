-- Mojo highlighting.
--
-- Three layers, because no single one covers every file:
--
--   1. after/syntax/mojo.vim -- keywords/strings/comments/numbers. Always
--      works: no parser, no server, no project. This is the floor.
--   2. treesitter -- identifiers, types, parameters, calls, punctuation. Needs
--      only the parser, so it works on a throwaway ~/scratch.mojo as well as
--      inside a project. This is what makes Mojo look like every other
--      language here.
--   3. LSP semantic tokens -- compiler-accurate properties/classes/methods,
--      layered over treesitter. Only works where mojo-lsp-server can actually
--      resolve the file's imports, i.e. inside a Mojo project.
--
-- nvim-treesitter ships no Mojo grammar and rejects runtime-registered ones
-- ("skipping unsupported language: mojo"), so `./install` builds the parser
-- into ~/.local/share/nvim/site/parser/mojo.so, which Neovim finds by name.
-- LazyVim only auto-starts treesitter for languages nvim-treesitter knows
-- about, so Mojo needs starting by hand.

local warned = false

local function start_treesitter(buf)
  if vim.treesitter.highlighter.active[buf] then
    return
  end
  if not pcall(vim.treesitter.language.inspect, "mojo") then
    if not warned then
      warned = true
      vim.notify(
        "Mojo treesitter parser missing -- run ./install in the dotfiles repo "
          .. "for full highlighting (falling back to syntax rules)",
        vim.log.levels.WARN
      )
    end
    return
  end
  -- Leaves the syntax file in place as the fallback if this fails.
  pcall(vim.treesitter.start, buf, "mojo")
end

local function link_mojo_groups()
  -- mojo-lsp-server's own token type for `self`; nothing links it by default.
  -- @lsp.type.variable is deliberately NOT linked: colorschemes leave it unset
  -- so treesitter owns plain variables, and linking it would let the LSP's flat
  -- `variable` outrank treesitter's more precise @variable.parameter, since
  -- semantic tokens sit at a higher priority.
  vim.api.nvim_set_hl(0, "@lsp.type.specialVariable.mojo", { link = "@variable.builtin" })
end

-- mojo-lsp-server answers the first textDocument/semanticTokens/full with null
-- while it is still indexing, and never sends a workspace/semanticTokens/
-- refresh once it has finished. Neovim asks once and caches the empty answer.
-- Re-ask on every plausible trigger and stop as soon as tokens arrive.
local RETRY_MS = { 200, 600, 1500, 3000, 6000 }

-- Reads vim.lsp.semantic_tokens' private state: there is no public way to ask
-- whether a buffer holds tokens. Guarded so a Neovim refactor degrades into
-- "retry the whole schedule" rather than erroring on every event.
local function has_tokens(buf)
  local ok, highlighter = pcall(function()
    return vim.lsp.semantic_tokens.__STHighlighter.active[buf]
  end)
  if not ok or not highlighter then
    return false
  end
  for _, state in pairs(highlighter.client_state or {}) do
    local highlights = (state.current_result or {}).highlights
    if highlights and #highlights > 0 then
      return true
    end
  end
  return false
end

local function refresh_until_tokens(buf)
  for _, delay in ipairs(RETRY_MS) do
    vim.defer_fn(function()
      if vim.api.nvim_buf_is_valid(buf) and not has_tokens(buf) then
        pcall(vim.lsp.semantic_tokens.force_refresh, buf)
      end
    end, delay)
  end
end

local function mojo_client(client_id)
  local client = vim.lsp.get_client_by_id(client_id)
  return client and client.name == "mojo" and client or nil
end

return {
  {
    "neovim/nvim-lspconfig",
    init = function()
      link_mojo_groups()
      vim.api.nvim_create_autocmd("ColorScheme", { callback = link_mojo_groups })

      vim.api.nvim_create_autocmd("FileType", {
        pattern = "mojo",
        callback = function(ev)
          start_treesitter(ev.buf)
        end,
      })

      -- The server reports a progress cycle per file it compiles; its end is
      -- the earliest point tokens might be ready.
      vim.api.nvim_create_autocmd("LspProgress", {
        pattern = "end",
        callback = function(args)
          local client = mojo_client(args.data.client_id)
          if client then
            for buf in pairs(client.attached_buffers) do
              refresh_until_tokens(buf)
            end
          end
        end,
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          if mojo_client(args.data.client_id) then
            refresh_until_tokens(args.buf)
          end
        end,
      })

      -- Editing makes Neovim re-request, which can land on another null and
      -- drop the buffer back to treesitter-only colour. Debounced so a burst
      -- of keystrokes schedules one recovery, not one per keypress.
      local pending = {}
      vim.api.nvim_create_autocmd({ "TextChanged", "InsertLeave" }, {
        pattern = "*.mojo",
        callback = function(args)
          if pending[args.buf] then
            return
          end
          pending[args.buf] = true
          vim.defer_fn(function()
            pending[args.buf] = nil
            if vim.api.nvim_buf_is_valid(args.buf) and not has_tokens(args.buf) then
              refresh_until_tokens(args.buf)
            end
          end, 1500)
        end,
      })
    end,
  },
}
