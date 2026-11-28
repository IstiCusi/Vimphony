return {
  "kylechui/nvim-surround",
  version = "*",
  keys = require("keymaps").surround,
  init = function()
    vim.g.nvim_surround_no_mappings = true
  end,
  opts = {},
}
