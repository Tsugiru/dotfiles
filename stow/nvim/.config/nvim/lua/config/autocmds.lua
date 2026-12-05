local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Auto-reload files changed outside of Neovim
autocmd({ "FocusGained", "BufEnter" }, {
  group = augroup("dotfiles_checktime", { clear = true }),
  callback = function()
    if vim.o.buftype ~= "nofile" then
      vim.cmd("checktime")
    end
  end,
})

-- 2-space indentation for Lua
autocmd("FileType", {
  group = augroup("dotfiles_lua_indent", { clear = true }),
  pattern = "lua",
  callback = function()
    vim.opt_local.shiftwidth = 2
  end,
})

-- Briefly highlight yanked text
autocmd("TextYankPost", {
  group = augroup("dotfiles_highlight_yank", { clear = true }),
  callback = function()
    (vim.hl or vim.highlight).on_yank()
  end,
})
