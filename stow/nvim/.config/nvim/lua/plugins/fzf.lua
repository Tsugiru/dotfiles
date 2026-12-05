return {
  "ibhagwan/fzf-lua",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  cmd = "FzfLua",
  keys = {
    { "<leader>p", "<cmd>FzfLua files<cr>", desc = "Find files" },
    { "<leader>b", "<cmd>FzfLua buffers<cr>", desc = "Find open buffers" },
    { "<leader>g", "<cmd>FzfLua git_status<cr>", desc = "Find modified git files" },
    { "<leader>/", "<cmd>FzfLua live_grep<cr>", desc = "Live grep in project" },
  },
  opts = {},
}
