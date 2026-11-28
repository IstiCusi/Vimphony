return {
  "nvim-treesitter/nvim-treesitter",
  -- Neorg und die inkrementelle Auswahl verwenden die master-Schnittstelle.
  branch = "master",
  name = "nvim-treesitter",
  lazy = false,
  build = ":TSUpdate",
  dependencies = {
    { "windwp/nvim-ts-autotag", opts = {} },
  },
  config = function()
    require("config.compat").treesitter_generation()
    require("config.treesitter_queries").setup()
    local parser_config = require("nvim-treesitter.parsers").get_parser_configs()

    parser_config.norg = {
      install_info = {
        url = "https://github.com/nvim-neorg/tree-sitter-norg",
        files = { "src/parser.c", "src/scanner.cc" },
        branch = "main",
      },
    }

    parser_config.norg_meta = {
      install_info = {
        url = "https://github.com/nvim-neorg/tree-sitter-norg-meta",
        files = { "src/parser.c" },
        branch = "main",
      },
    }

    local treesitter = require("nvim-treesitter.configs")

    local parser_root = vim.fn.stdpath("config") .. "/installations/treesitter"
    vim.fn.mkdir(parser_root, "p")
    vim.opt.rtp:prepend(parser_root)
    treesitter.setup({
      parser_install_dir = parser_root,
      highlight = { enable = true },
      indent = { enable = true },

      ensure_installed = {
        "cpp",
        "c",
        "rust",
        "python",
        "latex",
        "bash",
        "lua",
        "json",
        "css",
        "javascript",
        "typescript",
        "tsx",
        "yaml",
        "html",
        "prisma",
        "markdown",
        "markdown_inline",
        "svelte",
        "graphql",
        "vim",
        "gitignore",
        "query",
        "vimdoc",
        "zig",

        "norg",
        "norg_meta",
      },

      incremental_selection = {
        enable = true,
        keymaps = require("keymaps").treesitter,
      },
    })
  end,
}
