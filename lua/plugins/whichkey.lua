return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    spec = require("keymaps").groups,
    icons = { rules = require("keymaps").which_key_icons },
  },
}
