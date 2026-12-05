return {
  "nvim-tree/nvim-tree.lua",
  cmd = "NvimTreeToggle",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  opts = {
    on_attach = require("keymaps").nvimtree,
    view = { width = 35, relativenumber = true, preserve_window_proportions = true },
    renderer = {
      indent_markers = { enable = true },
      icons = { glyphs = {
        folder = { arrow_closed = "", arrow_open = "" },
      } },
    },
    actions = { open_file = { window_picker = { enable = false } } },
    filters = { custom = { ".DS_Store" } },
    git = { ignore = false },
  },
  config = function(_, opts)
    require('nvim-tree').setup(opts)
    local api = require('nvim-tree.api')
    local previous = {}
    api.events.subscribe(api.events.Event.TreePreOpen, function()
      local saved = {}
      previous[vim.api.nvim_get_current_tabpage()] = saved
      for _, window in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.api.nvim_win_get_config(window).relative == '' then
          saved[window] = { width = vim.api.nvim_win_get_width(window), height = vim.api.nvim_win_get_height(window) }
        end
      end
    end)
    api.events.subscribe(api.events.Event.TreeClose, function()
      local tab = vim.api.nvim_get_current_tabpage()
      local saved = previous[tab]; previous[tab] = nil
      vim.schedule(function()
        if not saved or not vim.api.nvim_tabpage_is_valid(tab) then return end
        local windows = {}
        for _, window in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
          if vim.api.nvim_win_get_config(window).relative == '' then windows[window] = true end
        end
        -- Restore proportions only if the temporary tree was the sole layout
        -- change. New tabs, splits or debug panels keep their current layout.
        if vim.tbl_count(windows) ~= vim.tbl_count(saved) then return end
        for window in pairs(windows) do if not saved[window] then return end end
        for window, size in pairs(saved) do
          vim.api.nvim_win_set_width(window, size.width)
          vim.api.nvim_win_set_height(window, size.height)
        end
      end)
    end)
  end,
}
