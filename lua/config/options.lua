-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Soft-wrap long lines so code stays readable when side panels (Claude, the file tree) make the
-- window narrow. Wrapped parts stay indented a little further than the line they continue.
-- Toggle per window with <leader>uw.
vim.opt.wrap = true
vim.opt.breakindent = true
vim.opt.breakindentopt = "shift:2"
