local M = {}
function M.setup()
  ---  ---------------------- Existing Lua Helpers -----------------------------
  -- Keep the old :lua entry points for personal scripts as well as keymaps.
  -- Implementations live in their feature module; these aliases do not load
  -- a plugin until they are actually used.
  local function action(name)
    return function(...) return require("config.actions")[name](...) end
  end
  _G.OilOpen = action("oil_open")
  _G.OilOpenSplit = action("oil_split")
  _G.ToggleHlsearch = action("toggle_search")
  _G.ToggleCopilot = action("toggle_copilot")
  _G.print_with_minted = action("print_buffer")
  _G.SearchManPageForCurrentWord = function() return require("config.help").manual() end

  ---  ------------------------ Format and Save ---------------------------------
  vim.api.nvim_create_user_command("W", function(opts)
    require("config.compat").format()
    vim.api.nvim_cmd({ cmd = "write", args = opts.fargs, bang = opts.bang }, {})
  end, { nargs = "?", bang = true, complete = "file", desc = "Format and write buffer" })
  vim.api.nvim_create_user_command("WA", function()
    -- Original WA: format the current buffer, then write all modified buffers.
    require("config.compat").format()
    vim.cmd.wall()
  end, { desc = "Format current buffer and write all" })
  vim.api.nvim_create_user_command("FixWhiteSpace", function()
    local bufnr = vim.api.nvim_get_current_buf()
    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
    local modified = false

    for i, line in ipairs(lines) do
      local cleaned = line:gsub("%s+$", "")
      if cleaned ~= line then
        lines[i] = cleaned
        modified = true
      end
    end

    if modified then
      vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
    end
  end, { desc = "Remove trailing whitespace" })

  vim.api.nvim_create_user_command("PyHelpSmart", function()
    require("config.help").python()
  end, { desc = "Show Python documentation for the symbol under the cursor" })
end
return M
