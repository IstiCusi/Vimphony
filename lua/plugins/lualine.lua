return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    local lualine = require("lualine")
    local lazy_status = require("lazy.status")

    local colors = {
      blue = "#65D1FF",
      green = "#3EFFDC",
      violet = "#FF61EF",
      yellow = "#FFDA7B",
      red = "#FF4A4A",
      fg = "#c3ccdc",
      bg = "#2b5938",
      inactive_bg = "#2c3043",
    }

    local my_lualine_theme = {
      normal = {
        a = { bg = colors.blue, fg = colors.bg, gui = "bold" },
        b = { bg = colors.bg, fg = colors.fg },
        c = { bg = colors.bg, fg = colors.fg },
      },
      insert = {
        a = { bg = colors.green, fg = colors.bg, gui = "bold" },
        b = { bg = colors.bg, fg = colors.fg },
        c = { bg = colors.bg, fg = colors.fg },
      },
      visual = {
        a = { bg = colors.violet, fg = colors.bg, gui = "bold" },
        b = { bg = colors.bg, fg = colors.fg },
        c = { bg = colors.bg, fg = colors.fg },
      },
      command = {
        a = { bg = colors.yellow, fg = colors.bg, gui = "bold" },
        b = { bg = colors.bg, fg = colors.fg },
        c = { bg = colors.bg, fg = colors.fg },
      },
      replace = {
        a = { bg = colors.red, fg = colors.bg, gui = "bold" },
        b = { bg = colors.bg, fg = colors.fg },
        c = { bg = colors.bg, fg = colors.fg },
      },
      inactive = {
        a = { bg = colors.inactive_bg, fg = colors.fg, gui = "bold" },
        b = { bg = colors.inactive_bg, fg = colors.fg },
        c = { bg = colors.inactive_bg, fg = colors.fg },
      },
    }

    local function ssh_status()
      if vim.env.SSH_CONNECTION then
        return " " .. vim.fn.hostname() -- Symbol + Hostname
      end
      return ""
    end

    -- local function copilot_status()
    -- 	return vim.g.copilot_enabled and "✈️" or ""
    -- end
    --
    -- vim.defer_fn(function()
    -- 	require("copilot.api").register_status_notification_handler(function(data)
    -- 		vim.g.copilot_enabled = data.status == "Normal"
    -- 		lualine.refresh() -- Aktualisiert lualine
    -- 	end)
    -- end, 100)

    local function filetype_with_compiler()
      local clective = package.loaded.clective
      return clective and clective.status() or vim.bo.filetype
    end

    local function copilot_status()
      if vim.g.copilot_enabled then
        return "✈️ " -- GitHub Copilot Icon (nf-fa-github-alt oder ähnliches)
      else
        return ""
      end
    end

    lualine.setup({
      options = {
        theme = my_lualine_theme,
      },
      sections = {
        lualine_x = {
          { copilot_status },
          {
            lazy_status.updates,
            cond = lazy_status.has_updates,
            color = { fg = "#ff9e64" },
          },
          { ssh_status },
          { "encoding" },
          { "fileformat" },
          { filetype_with_compiler },
        },
      },
    })
  end,
}
