local opt = vim.opt

-- Completion & UI
opt.completeopt = { "menu", "menuone", "noselect" }
opt.termguicolors = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.pumheight = 10

if vim.fn.has("nvim-0.11") == 1 then
  vim.o.winborder = "rounded"
end

-- File reload & search
opt.autoread = true
opt.incsearch = true
opt.hlsearch = true

-- Line numbers
opt.number = true
opt.relativenumber = true
opt.numberwidth = 3

-- Indentation
opt.tabstop = 8
opt.softtabstop = 0
opt.expandtab = true
opt.shiftwidth = 4
opt.smarttab = true
