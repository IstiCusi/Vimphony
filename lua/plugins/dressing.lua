return {
  "stevearc/dressing.nvim",
  event = "VeryLazy",
  opts = {
    input = {
      get_config = function(options)
        if options.kind == "vimphony-debug-value" then
          return { mappings = { i = { ["<Esc>"] = "Close" } } }
        end
      end,
    },
  },
}
