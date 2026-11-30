-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Use absolute line numbers
vim.opt.relativenumber = false

-- Enable mouse support
vim.opt.mouse = "a"

-- System clipboard integration (pbcopy/pbpaste on macOS, Wayland on Omarchy)
vim.opt.clipboard = "unnamedplus"

-- Omarchy's clipboard helper, Linux only: copy over ssh with or without tmux
-- (OSC 52), and no ten-second paste hang in terminals that do not answer
-- clipboard reads. On macOS its paste would read the tmux buffer instead of
-- the macOS clipboard, so it stays off there.
if vim.fn.has("linux") == 1 then
  require("config.remote_clipboard").setup()
end
