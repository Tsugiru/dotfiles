-- Disable netrw at the very start (required by nvim-tree)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Leader keys (must be set before lazy.nvim loads plugins)
vim.g.mapleader = " "
vim.g.maplocalleader = ","

require("config.options")
require("config.keymaps")
require("config.autocmds")

-- Force Git's classic 'files' ref backend when cloning plugins inside Neovim.
-- Git 2.51+ can default to 'reftable', which writes "ref: refs/heads/.invalid"
-- into .git/HEAD and breaks lazy.nvim's lockfile parser ("commit is nil").
if not vim.g.dotfiles_git_refformat_set then
  vim.g.dotfiles_git_refformat_set = true
  local n = tonumber(vim.env.GIT_CONFIG_COUNT or "0") or 0
  vim.env.GIT_CONFIG_COUNT = tostring(n + 1)
  vim.env["GIT_CONFIG_KEY_" .. n] = "init.defaultRefFormat"
  vim.env["GIT_CONFIG_VALUE_" .. n] = "files"
end

-- Bootstrap folke/lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
local uv = vim.uv or vim.loop
if not uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git",
    "-c",
    "init.defaultRefFormat=files",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
    }, true, {})
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
  install = {
    colorscheme = { "tokyonight-night" },
  },
  checker = {
    enabled = false,
  },
  change_detection = {
    notify = false,
  },
})
