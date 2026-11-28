-- Derived from toggle-lsp-diagnostics.nvim; license: doc/licenses/toggle-lsp-diagnostics.LICENSE.
local M = {
  settings = {
    all = true,
    start_on = true,
    defaults = {
      virtual_text = true,
      signs = { text = { [vim.diagnostic.severity.ERROR] = " ", [vim.diagnostic.severity.WARN] = " ", [vim.diagnostic.severity.HINT] = "󰛩 ", [vim.diagnostic.severity.INFO] = " " } },
      underline = true,
      update_in_insert = false,
    },
  },
}

-- Utility: safely apply diagnostic config
local function safe_diagnostic_config(conf)
  if type(conf) ~= "table" then
    conf = {}
  end

  local ok, err = pcall(vim.diagnostic.config, conf)
  if not ok then
    vim.notify(
      "[toggle-lsp-diagnostics] Failed to apply diagnostic config: " .. tostring(err),
      vim.log.levels.WARN
    )
  end
end

-- Merge user-provided overrides with defaults
local function merge(tbl1, tbl2)
  local result = vim.deepcopy(tbl1)
  for k, v in pairs(tbl2 or {}) do
    result[k] = v
  end
  return result
end

-- (Re)configure diagnostics
function M.configure_diagnostics(settings)
  local conf = merge(M.settings.defaults, settings or {})
  safe_diagnostic_config(conf)
end

-- Turn diagnostics completely off
function M.turn_off_diagnostics()
  M.configure_diagnostics({
    virtual_text = false,
    signs = false,
    underline = false,
    update_in_insert = false,
  })
  M.settings.all = false
  vim.notify("[LSP] Diagnostics OFF", vim.log.levels.INFO)
end

-- Restore defaults
function M.turn_on_diagnostics_default()
  M.configure_diagnostics(M.settings.defaults)
  M.settings.all = true
  vim.notify("[LSP] Diagnostics ON", vim.log.levels.INFO)
end

-- Force enable everything
function M.turn_on_diagnostics()
  M.configure_diagnostics({
    virtual_text = true,
    signs = true,
    underline = true,
    update_in_insert = false,
  })
  M.settings.all = true
  vim.notify("[LSP] Diagnostics ON (force)", vim.log.levels.INFO)
end

-- Toggle everything on/off
function M.toggle_diagnostics()
  if M.settings.all then
    M.turn_off_diagnostics()
  else
    M.turn_on_diagnostics_default()
  end
end

-- Toggle a single diagnostic component (e.g. virtual_text)
function M.toggle_diagnostic(name)
  local current = vim.diagnostic.config()[name]
  if type(current) ~= "boolean" then
    current = M.settings.defaults[name] or false
  end
  local new_val = not current
  safe_diagnostic_config({ [name] = new_val })
  vim.notify(
    string.format("[LSP] %s %s", name, new_val and "enabled" or "disabled"),
    vim.log.levels.INFO
  )
end

-- Simple convenience wrappers
function M.toggle_virtual_text() M.toggle_diagnostic("virtual_text") end
function M.toggle_signs() M.toggle_diagnostic("signs") end
function M.toggle_underline() M.toggle_diagnostic("underline") end
function M.toggle_update_in_insert() M.toggle_diagnostic("update_in_insert") end

-- Initialize (can be called by plugin loader)
function M.init(opts)
  opts = opts or {}
  if opts.start_on == false then
    M.turn_off_diagnostics()
  else
    M.configure_diagnostics(M.settings.defaults)
  end
end

-- Keep the historical Plug target spelling as a working compatibility alias.
M.turn_on_default_diagnostics = M.turn_on_diagnostics_default

function M.setup()
  M.init({ start_on = false })
  vim.g.toggle_lsp_diagnostics_loaded_install = 1
  local commands = {
    ToggleDiag = "toggle_diagnostics",
    ToggleDiagDefault = "turn_on_diagnostics_default",
    ToggleDiagOn = "turn_on_diagnostics",
    ToggleDiagOff = "turn_off_diagnostics",
  }
  for command, method in pairs(commands) do
    vim.api.nvim_create_user_command(command, function() M[method]() end, { force = true })
  end
  local plugs = {
    ["toggle-lsp-diag-underline"] = "toggle_underline",
    ["toggle-lsp-diag-signs"] = "toggle_signs",
    ["toggle-lsp-diag-vtext"] = "toggle_virtual_text",
    ["toggle-lsp-diag-update_in_insert"] = "toggle_update_in_insert",
    ["toggle-lsp-diag-default"] = "turn_on_diagnostics_default",
    ["toggle-lsp-diag"] = "toggle_diagnostics",
    ["toggle-lsp-diag-off"] = "turn_off_diagnostics",
    ["toggle-lsp-diag-on"] = "turn_on_diagnostics",
  }
  for plug, method in pairs(plugs) do
    vim.keymap.set("n", "<Plug>(" .. plug .. ")", function() M[method]() end, { silent = true })
  end
end

return M

