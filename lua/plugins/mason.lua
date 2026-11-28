return {
  {
    "mason-org/mason.nvim",
    version = "^2.0.0",
    opts = {
      install_root_dir = vim.fn.stdpath("config") .. "/installations/mason",
      ui = { icons = { package_installed = "✓", package_pending = "➜", package_uninstalled = "✗" } },
    },
  },
  {
    "mason-org/mason-lspconfig.nvim",
    version = "^2.0.0",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      automatic_enable = false, -- config.lsp owns activation, including the ZVM/local servers.
      ensure_installed = {
        "lua_ls",
        "pyright",
        "clangd",
        "rust_analyzer",
        "svelte",
        "graphql",
        "emmet_ls",
        "matlab_ls",
        "csharp_ls@0.16.0", -- .NET 8 SDK; 0.17+ targets newer .NET versions.
        "jdtls",
        "html",
        "cssls",
        "tailwindcss",
        "prismals",
        "omnisharp@v1.39.15", -- Valid -net6.0 release asset; built-in roll-forward supports .NET 8.
      },
    },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = {
        "prettier",
        "stylua",
        "isort",
        "black",
        "pylint",
        "eslint_d",
        "clang-format",
        "shfmt",
        "google-java-format",
        "clang-tidy",
        "luacheck",
        "checkstyle",
      },
    },
  },
}
