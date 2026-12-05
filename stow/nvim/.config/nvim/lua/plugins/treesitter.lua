local parsers = {
  "bash",
  "c",
  "cpp",
  "go",
  "javascript",
  "lua",
  "luadoc",
  "markdown",
  "markdown_inline",
  "python",
  "typescript",
  "vim",
  "vimdoc",
}

local has_012 = vim.fn.has("nvim-0.12") == 1

return {
  "nvim-treesitter/nvim-treesitter",
  branch = has_012 and "main" or "master",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    if has_012 then
      local ts = require("nvim-treesitter")
      if vim.fn.executable("tree-sitter") == 1 then
        ts.install(parsers)
      end
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("dotfiles_treesitter", { clear = true }),
        callback = function(ev)
          pcall(vim.treesitter.start, ev.buf)
        end,
      })
    else
      require("nvim-treesitter.configs").setup({
        ensure_installed = parsers,
        highlight = { enable = true },
        incremental_selection = {
          enable = true,
          keymaps = {
            init_selection = "<C-space>",
            node_incremental = "<C-space>",
            scope_incremental = "<C-s>",
            node_decremental = "<C-x>",
          },
        },
      })
    end
  end,
}
