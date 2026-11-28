return {
  {
    "nvim-neorg/neorg",
    dependencies = {
      "nvim-neorg/lua-utils.nvim",
      "MunifTanjim/nui.nvim",
      "pysan3/pathlib.nvim",
      "nvim-neotest/nvim-nio",
    },
    enabled = true,
    lazy = false,
    version = "*",
    config = function()
      require("neorg").setup({
        load = {
          ["core.defaults"] = {},

          ["core.integrations.treesitter"] = {
            config = {
              configure_parsers = false,
              warn_missing_parsers = false,
            },
          },

          ["core.dirman"] = {
            config = {
              default_workspace = "notes",
              workspaces = {
                notes = "~/Development/norg_notes",
              },
              index = "index.norg",
              use_popup = true,
            },
          },

          ["core.summary"] = {},

          ["core.tangle"] = {
            config = {
              tangle_on_write = true,
            },
          },

          ["core.concealer"] = {
            config = {},
          },

          ["core.itero"] = {},
          ["core.promo"] = {},
          ["core.qol.toc"] = {},
          ["core.qol.todo_items"] = {},
          ["core.export"] = {},

          ["core.esupports.metagen"] = {
            config = {
              update_date = false,
            },
          },
        },
      })
    end,
  },
}
