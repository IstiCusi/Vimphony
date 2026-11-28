return {
  "folke/todo-comments.nvim",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = { "nvim-lua/plenary.nvim" },
  keys = require("keymaps").todo,
  opts = {
    signs = true,
    keywords = {
      MARK = { icon = "☢", color = "info" },
      FIXED = { icon = "🩹", color = "info" },
    },
  },
}
