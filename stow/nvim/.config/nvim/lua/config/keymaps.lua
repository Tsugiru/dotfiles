local map = vim.keymap.set

-- Move current line up/down
map("n", "<leader>_", "ddkP", { desc = "Move line up" })
map("n", "<leader>-", "ddp", { desc = "Move line down" })

-- Exit insert mode with jj / JJ (disable Esc in insert mode)
map("i", "jj", "<Esc>", { desc = "Exit insert mode" })
map("i", "JJ", "<Esc>", { desc = "Exit insert mode" })
map("i", "<Esc>", "<Nop>")

-- Uppercase current word
map("i", "<C-u>", "<Esc>lviwUi", { desc = "Uppercase word" })
map("n", "<leader><C-u>", "viwU", { desc = "Uppercase word" })

-- Quick config edit & reload
map("n", "<leader>ev", "<cmd>vsplit $MYVIMRC<cr>", { desc = "Edit init.lua in vsplit" })
map("n", "<leader>sv", "<cmd>source $MYVIMRC<cr>", { desc = "Reload init.lua" })

-- Clear search highlight
map("n", "<leader>,", "<cmd>nohlsearch<cr>", { desc = "Clear search highlights" })

-- Toggle between C/C++ source and header (supports both Nvim 0.11+ and older lspconfig)
map("n", "<leader>o", function()
  if vim.fn.exists(":LspClangdSwitchSourceHeader") == 2 then
    vim.cmd("LspClangdSwitchSourceHeader")
  elseif vim.fn.exists(":ClangdSwitchSourceHeader") == 2 then
    vim.cmd("ClangdSwitchSourceHeader")
  else
    vim.notify("clangd is not attached to this buffer", vim.log.levels.WARN)
  end
end, { desc = "Switch C/C++ source/header" })
