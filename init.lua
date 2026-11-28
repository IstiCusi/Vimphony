---        ▛▀▖▌              ▝▌   ▙ ▌         ▗      ▞▀▖   ▐
---        ▙▄▘▛▀▖▞▀▖▛▀▖▞▀▖▛▀▖▝▞▀▘ ▌▌▌▞▀▖▞▀▖▌ ▌▄ ▛▚▀▖ ▚▄ ▞▀▖▜▀ ▌ ▌▛▀▖
---        ▌  ▌ ▌▌ ▌▌ ▌▌ ▌▌ ▌ ▝▀▖ ▌▝▌▛▀ ▌ ▌▐▐ ▐ ▌▐ ▌ ▖ ▌▛▀ ▐ ▖▌ ▌▙▄▘
---        ▘  ▘ ▘▝▀ ▘ ▘▝▀ ▘ ▘ ▀▀  ▘ ▘▝▀▘▝▀  ▘ ▀▘▘▝ ▘ ▝▀ ▝▀▘ ▀ ▝▀▘▌

---  ------------------------- Compatibility ----------------------------------
-- Personal Neovim setup. Keep key choices in lua/keymaps.lua.
require("config.compat").check_version()

---  ---------------------- Options and Keymaps --------------------------------
require("config.options")
require("keymaps").setup()
require("config.diagnostics").setup()
---  ------------------------- Setup Plugins ----------------------------------
require("config.lazy")
---  ------------------------ Personal Helpers --------------------------------
require("config.commands").setup()
require("config.rootmeta")
require("config.zig_links")
require("config.paths").setup()
require("config.scratch").setup()

if vim.env.TERM == "linux" then
  vim.cmd.colorscheme("blue")
end
