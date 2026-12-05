local servers = { "clangd", "lua_ls" }

local server_settings = {
  lua_ls = {
    settings = {
      Lua = {
        runtime = { version = "LuaJIT" },
        diagnostics = {
          globals = { "vim", "love" },
          disable = { "lowercase-global" },
        },
        completion = {
          callSnippet = "Both",
        },
      },
    },
  },
}

local has_011 = vim.fn.has("nvim-0.11") == 1

return {
  {
    "mason-org/mason.nvim",
    opts = {},
  },
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      {
        "mason-org/mason-lspconfig.nvim",
        version = has_011 and nil or "^1.0.0",
      },
      "saghen/blink.cmp",
    },
    config = function()
      vim.diagnostic.config({
        virtual_text = false,
        update_in_insert = true,
        underline = true,
        severity_sort = true,
        float = {
          focusable = true,
          style = "minimal",
          border = "rounded",
          source = true,
          header = "",
          prefix = "",
        },
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("dotfiles_lsp_attach", { clear = true }),
        callback = function(ev)
          local bufnr = ev.buf
          local map = function(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
          end

          map("gD", vim.lsp.buf.declaration, "Goto declaration")
          map("gd", vim.lsp.buf.definition, "Goto definition")
          map("K", function()
            vim.lsp.buf.hover({ border = "rounded" })
          end, "Hover documentation")
          map("gI", vim.lsp.buf.implementation, "Goto implementation")
          map("gr", vim.lsp.buf.references, "Goto references")
          map("gl", vim.diagnostic.open_float, "Line diagnostics")
          map("<leader>lf", function()
            vim.lsp.buf.format({ async = true })
          end, "Format buffer")
          map("<leader>li", "<cmd>checkhealth vim.lsp<cr>", "LSP health info")
          map("<leader>lI", "<cmd>Mason<cr>", "Open Mason")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action")
          map("[d", function()
            if vim.diagnostic.jump then
              vim.diagnostic.jump({ count = -1, float = true })
            else
              vim.diagnostic.goto_prev()
            end
          end, "Previous diagnostic")
          map("]d", function()
            if vim.diagnostic.jump then
              vim.diagnostic.jump({ count = 1, float = true })
            else
              vim.diagnostic.goto_next()
            end
          end, "Next diagnostic")
          map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>ls", function()
            vim.lsp.buf.signature_help({ border = "rounded" })
          end, "Signature help")
          map("<leader>lq", vim.diagnostic.setloclist, "Diagnostics to loclist")

          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          local ok_illuminate, illuminate = pcall(require, "illuminate")
          if ok_illuminate and client then
            illuminate.on_attach(client)
          end
        end,
      })

      local capabilities = require("blink.cmp").get_lsp_capabilities()

      if has_011 then
        vim.lsp.config("*", {
          capabilities = capabilities,
        })
        for server, cfg in pairs(server_settings) do
          vim.lsp.config(server, cfg)
        end
        require("mason-lspconfig").setup({
          ensure_installed = servers,
          automatic_enable = true,
        })
      else
        require("mason-lspconfig").setup({
          ensure_installed = servers,
          automatic_installation = true,
        })
        local lspconfig = require("lspconfig")
        for _, server in ipairs(servers) do
          local opts = vim.tbl_deep_extend("force", { capabilities = capabilities }, server_settings[server] or {})
          lspconfig[server].setup(opts)
        end
      end
    end,
  },
}
