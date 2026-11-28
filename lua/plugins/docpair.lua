return {
  "IstiCusi/docpair.nvim",
  main = "docpair",
  lazy = false,
  opts = {
    initial_view = "text",
    views = { "text", "markdown", "raw", "notes" },
    comments = { hide = true, debounce_ms = 80 },
    info_filetype = "markdown",
    mappings = require("keymaps").docpair_local,
  },
  keys = require("keymaps").docpair,
}
