-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- IDE layout: the first time a real file is open in a session, show the file explorer on the left.
-- The cursor stays in your code. It doesn't open on the home screen or in a review, and if you close it
-- (<leader>e) it stays closed for the rest of the session.
local ide_explorer = vim.api.nvim_create_augroup("ide_explorer", { clear = true })

local function open_explorer(buf)
  if not _G.Snacks or not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" then
    return
  end
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" or vim.fn.isdirectory(name) == 1 then
    return -- empty buffer, or `nvim .` (snacks already shows the explorer for folders)
  end
  if vim.o.diff or vim.tbl_contains({ "gitcommit", "gitrebase" }, vim.bo[buf].filetype) then
    return
  end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "codediff-explorer" then
      return -- inside a review (<leader>gv), which has its own file list; wait for the next file you open
    end
  end
  vim.api.nvim_clear_autocmds({ group = ide_explorer }) -- only once per session
  if #Snacks.picker.get({ source = "explorer" }) == 0 then
    Snacks.explorer({ cwd = LazyVim.root(), enter = false })
  end
end

-- Wait until startup has finished (Snacks isn't loaded yet when `nvim file.ts` loads this file early)
vim.api.nvim_create_autocmd({ "BufReadPost", "UIEnter" }, {
  group = ide_explorer,
  callback = function()
    vim.schedule(function()
      open_explorer(vim.api.nvim_get_current_buf())
    end)
  end,
})

-- Without a file argument this file loads after startup, so check the current buffer now too
if vim.v.vim_did_enter == 1 then
  vim.schedule(function()
    open_explorer(vim.api.nvim_get_current_buf())
  end)
end
