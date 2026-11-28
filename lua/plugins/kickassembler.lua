return {
  "IstiCusi/kicknvim",
  ft = "kickass",
  config = function(plugin)
    -- The upstream installer assumes stdpath("data")/lazy. Expose the shipped
    -- manuals directly for this setup's custom plugin root instead.
    local manuals = plugin.dir .. "/manpages"
    vim.env.MANPATH = manuals .. ":" .. (vim.env.MANPATH or "")
    require("kicknvim").setup({
      kickass_path = "/home/phonon/Development/lang/C64-KickAssembler/KickAss.jar",
      keys = require("keymaps").kickass,
    })
  end,
}
