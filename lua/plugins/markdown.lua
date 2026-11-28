return {
  "MeanderingProgrammer/render-markdown.nvim",
  ft = "markdown",
  opts = {
    heading = {
      setext = false, -- Setext-Überschriften NICHT rendern/kollabieren
      border = false,
      border_virtual = false,
    },
    win_options = {},
  },
  dependencies = { "nvim-treesitter/nvim-treesitter" },
}
