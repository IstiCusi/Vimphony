return {
  -- Copilot Plugin (Lazy)
  {
    "zbirenbaum/copilot.lua",
    cmd = "Copilot",
    lazy = true,
    config = function()
      -- Nur diese Warnung unterdrücken
      local orig_notify = vim.notify
      vim.notify = function(msg, level, opts)
        if type(msg) == "string" and msg:match("%[Copilot%.lua%] copilot is disabled") then
          return
        end
        return orig_notify(msg, level, opts)
      end

      -- Initially disabled, as in the personal configuration.
      vim.g.copilot_enabled = false

      local node = vim.fn.expand("~/.nvm/versions/node/v24.9.0/bin/node")

      require("copilot").setup({
        panel = {
          enabled = true,
          auto_refresh = true,
          keymap = require("keymaps").copilot.panel,
          layout = {
            position = "bottom",
            ratio = 0.4,
          },
        },
        suggestion = {
          enabled = true,
          auto_trigger = true,
          hide_during_completion = true,
          debounce = 75,
          keymap = require("keymaps").copilot.suggestion,
        },
        filetypes = {
          yaml = false,
          markdown = false,
          help = false,
          gitcommit = false,
          gitrebase = false,
          hgcommit = false,
          svn = false,
          cvs = false,
          ["."] = false,
          ["*"] = true, -- Standard
        },
        copilot_node_command = (vim.fn.executable(node) == 1) and node or "node",
        -- copilot_node_command = "node",
        server_opts_overrides = {},
      })

      -- Status-Monitoring für lualine
      require("copilot.command").disable()
      vim.defer_fn(function()
        local ok, api = pcall(require, "copilot.api")
        if ok and api and api.register_status_notification_handler then
          api.register_status_notification_handler(function(data)
            vim.g.copilot_status = data.status
            vim.g.copilot_enabled = not require("copilot.client").is_disabled()
            vim.cmd("redrawstatus")
          end)
        end
      end, 100)
    end,
  },

  -- Copilot + cmp
  {
    "zbirenbaum/copilot-cmp",
    lazy = true,
    dependencies = { "zbirenbaum/copilot.lua", "hrsh7th/nvim-cmp" },
    config = function()
      require("copilot_cmp").setup()
    end,
  },
}
