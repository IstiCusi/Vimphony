return {
  "nvim-telescope/telescope.nvim",
  cmd = "Telescope",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons",
    "folke/trouble.nvim",
    "folke/todo-comments.nvim",
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    {
      "IstiCusi/nvim-zoxide",
      opts = { define_commands = true, path = "zoxide" },
    },
  },
  keys = require("keymaps").telescope,
  config = function()
    local telescope = require("telescope")
    telescope.setup({
      defaults = {
        path_display = { "smart" },
        mappings = require("keymaps").telescope_input(),
      },
      extensions = { zoxide = {} },
    })
    telescope.load_extension("fzf")
    telescope.load_extension("zoxide")
  end,
}
