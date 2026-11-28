return {
  "matze/vim-move",
  config = function()
    vim.g.move_key_modifier = require("keymaps").move_modifier
  end,
  lazy = false,
}
