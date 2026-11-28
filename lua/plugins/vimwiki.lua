return {
  "vimwiki/vimwiki",
  init = function()
    vim.filetype.add({ extension = { wiki = "vimwiki" } })
    vim.g.vimwiki_map_prefix = require("keymaps").wiki_prefix
    -- Konfiguration muss hier gesetzt werden, bevor das Plugin geladen wird
    vim.g.vimwiki_list = {
      {
        path = vim.fn.expand("~/Development/vimwikineo/"),
        syntax = "default",
        ext = ".wiki",
        links_space_char = " ", -- Leerzeichen in Links statt Unterstrich
      },
    }
    vim.g.vimwiki_ext2syntax = {
      wiki = "default",
    }

    -- Optional: Tagebuch-Syntax (wenn du diary-Funktion nutzt)
    -- vim.g.vimwiki_diary_rel_path = "diary/"
    -- vim.g.vimwiki_diary_index = "diary"
    -- vim.g.vimwiki_auto_diary_index = 1
  end,
  keys = require("keymaps").wiki_index,
  ft = { "vimwiki" },
}
