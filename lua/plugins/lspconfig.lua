return {
  "neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = {
    "hrsh7th/cmp-nvim-lsp",
    "mason-org/mason.nvim",
    "mason-org/mason-lspconfig.nvim",
    { "antosha417/nvim-lsp-file-operations", config = true },
  },
  config = function()
    require("config.lsp").setup()
  end,
}
