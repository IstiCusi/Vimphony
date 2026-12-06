-- Keep the pinned dap-ui mouse dispatch, with capability-aware presentation.
local M = {}

function M.colors()
  local colors = {
    VimphonyDebugAction = { link = 'DiagnosticWarn' },
    VimphonyDebugStop = { link = 'DiagnosticError' },
    VimphonyDebugDisabled = { fg = '#767676' },
  }
  for name, definition in pairs(colors) do
    vim.api.nvim_set_hl(0, name, definition)
    vim.api.nvim_set_hl(0, name .. 'NC', definition)
  end
end

function M.install(dap, actions)
  local controls = require('dapui.controls')
  local icons = require('dapui.config').controls.icons
  _G._dapui.unavailable = function() end
  controls.controls = function(active)
    local session = dap.session()
    local alive = session and not session.closed
    local ready = alive and session.initialized
    local paused = ready and session.stopped_thread_id ~= nil
    local busy = actions.project_active(session)
    local pending = actions.preparing()
    local step = paused and not busy and not actions.inflight(session)
    local buttons = {
      { 'play', alive and not paused and icons.pause or icons.play, not pending and (not alive or ready) },
      { 'step_into', icons.step_into, step },
      { 'step_over', icons.step_over, step },
      { 'step_out', icons.step_out, step },
      { 'project_step', '⇥ Projekt', step },
      { 'step_back', icons.step_back, step and session.capabilities.supportsStepBack == true },
      { 'run_last', icons.run_last, not pending and (not alive or ready) },
      { 'terminate', icons.terminate, alive or pending, true },
      { 'disconnect', icons.disconnect, ready, true },
    }
    local bar = {}
    for _, button in ipairs(buttons) do
      local enabled = button[3]
      local group = not enabled and 'VimphonyDebugDisabled' or button[4] and 'VimphonyDebugStop' or 'VimphonyDebugAction'
      if not active then group = group .. 'NC' end
      bar[#bar + 1] = ('  %%#%s#%%0@v:lua._dapui.%s@%s%%T%%*'):format(group, enabled and button[1] or 'unavailable', button[2])
    end
    return table.concat(bar)
  end
  M.colors()
  return function() controls.refresh_control_panel() end
end

return M
