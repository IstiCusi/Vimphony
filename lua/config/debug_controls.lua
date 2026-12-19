-- One set of actions for Space G, the DAP toolbar and project integrations.
local M = {}
local dap, ui
local finish_gui
local tabs, session_tabs, ended = {}, {}, {}
local inflight = {}
local gutters = {}
local workspace = require('config.debug_workspace')
local project_steps
local refresh_toolbar = function() end

local function state(tab)
  tab = tab or vim.api.nvim_get_current_tabpage()
  tabs[tab] = tabs[tab] or { intent = 0 }
  return tabs[tab], tab
end
local function bridge() return package.loaded['zigphony.debug'] end
local function preparing()
  local project = bridge()
  local status = project and project.status()
  return status and status.state ~= 'idle' and status.state ~= 'active' and status
end
local function notify(text)
  local panel = package.loaded['zigphony.ui']
  if not panel or not panel.message(text) then vim.notify(text, vim.log.levels.INFO) end
end
local function refresh_keys()
  local keys = package.loaded.keymaps
  if keys then keys.refresh_debug() end
end
local function current_session()
  local session = dap.session()
  if session then return session end
  for _, value in pairs(dap.sessions()) do dap.set_session(value); return value end
end
local function debugger_buffer(buffer)
  local ft = vim.bo[buffer].filetype
  return ft == 'dap-repl' or ft:match('^dapui_') ~= nil or vim.b[buffer]['dap-type'] ~= nil
end
local function source_context(tab)
  local value; value, tab = state(tab)
  local function configured(window)
    if not window or not vim.api.nvim_win_is_valid(window) or vim.api.nvim_win_get_tabpage(window) ~= tab then return false end
    local buffer = vim.api.nvim_win_get_buf(window)
    return vim.api.nvim_win_get_config(window).relative == '' and
      vim.bo[buffer].buftype == '' and dap.configurations[vim.bo[buffer].filetype] ~= nil
  end
  local current = vim.api.nvim_get_current_win()
  if configured(current) then return current end
  if configured(value.source) then return value.source end
  for _, window in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do if configured(window) then return window end end
end

local function remember_source(tab)
  local value = state(tab)
  if value.origin then return end
  local window = source_context(tab)
  if not window then return end
  value.layout = value.layout or workspace.capture(tab)
  value.origin = { window = window, buffer = vim.api.nvim_win_get_buf(window),
    view = vim.api.nvim_win_call(window, vim.fn.winsaveview) }
  value.source = window
end

local function layout_closed(tab)
  if not vim.api.nvim_tabpage_is_valid(tab) then return end
  vim.api.nvim_win_call(vim.api.nvim_tabpage_get_win(tab), function()
    vim.api.nvim_exec_autocmds('User', { pattern = 'VimphonyDebugLayoutClosed', modeline = false, data = { tab = tab } })
  end)
end

---Serialize step/pause requests until the adapter has supplied the next frame.
function M.command(action)
  local session = current_session()
  if not session then return false end
  local previous = inflight[session.id]
  if previous and session.stopped_thread_id and session.current_frame ~= previous.frame then
    inflight[session.id], previous = nil, nil
  end
  if previous then
    notify('Der letzte Debug-Befehl wird noch ausgeführt.'); return false
  end
  local request = { action = action, frame = session.current_frame }
  inflight[session.id] = request
  local ok, error
  if action == 'step_over' then ok, error = pcall(dap[action], { granularity = 'line' })
  else ok, error = pcall(dap[action]) end
  if not ok then inflight[session.id] = nil; notify('Debug-Befehl fehlgeschlagen: ' .. tostring(error)); return false end
  refresh_toolbar()
  vim.defer_fn(function() if inflight[session.id] == request then inflight[session.id] = nil; refresh_toolbar() end end, 5000)
  return true
end

---Start, resume or pause; a pending project preparation is never duplicated.
function M.play()
  local pending = preparing()
  if pending then notify('Debug-Start läuft. Space Gq bricht die Vorbereitung ab.'); return false end
  local session = current_session()
  if session then
    project_steps.cancel(session)
    if not session.initialized then notify('Der Debugger wird noch initialisiert.'); return false end
    return M.command(session.stopped_thread_id and 'continue' or 'pause')
  end
  if debugger_buffer(vim.api.nvim_get_current_buf()) then
    local source = source_context()
    if not source then notify('Zum Start eine Quelldatei mit Debug-Konfiguration öffnen; dann Space Gc verwenden.'); return false end
    local accepted
    vim.api.nvim_win_call(source, function() accepted = M.play() end)
    return accepted
  end
  local project = bridge()
  if project and (vim.bo.filetype == 'zig' or vim.bo.filetype == 'zigphony') then
    return require('zigphony.actions').debug()
  end
  dap.continue()
  return true
end

---Step only the existing stopped session. Step keys never launch a program.
function M.step(action)
  local session = current_session()
  if session then project_steps.cancel(session) end
  if preparing() then notify('Debug-Start läuft; noch kein Quelltextschritt möglich.'); return false end
  if not session then notify('Keine Debug-Sitzung. Space Gc startet den Debugger.'); return false end
  if not session.initialized then notify('Der Debugger wird noch initialisiert.'); return false end
  if not session.stopped_thread_id then notify('Das Programm läuft. Space Gc hält es an.'); return false end
  return M.command(action)
end
function M.step_over() return M.step('step_over') end
function M.step_into() return M.step('step_into') end
function M.step_out() return M.step('step_out') end
function M.project_step()
  local session = current_session()
  if preparing() then notify('Debug-Start läuft; noch kein Projekt-Schritt möglich.'); return false end
  if not session then notify('Keine Debug-Sitzung. Space Gc startet den Debugger.'); return false end
  if not session.initialized then notify('Der Debugger wird noch initialisiert.'); return false end
  if not session.stopped_thread_id then notify('Das Programm läuft. Space Gc hält es an.'); return false end
  if inflight[session.id] then notify('Der letzte Debug-Befehl wird noch ausgeführt.'); return false end
  return project_steps.start(session)
end
function M.step_back()
  local session = current_session()
  if session and not session.capabilities.supportsStepBack then
    notify('Dieser Debugger unterstützt kein Rückwärtsschreiten.'); return false
  end
  return M.step('step_back')
end
function M.toggle_breakpoint() dap.toggle_breakpoint() end

function M.stop()
  local pending, project = preparing(), bridge()
  if pending and project.cancel(pending.root) then
    notify('Debug-Vorbereitung abgebrochen.'); refresh_keys(); return true
  end
  local session = current_session()
  if not session then notify('Keine Debug-Sitzung aktiv.'); return false end
  project_steps.cancel(session)
  dap.terminate()
  return true
end
function M.restart()
  if preparing() then notify('Debug-Start läuft. Space Gq bricht ihn ab.'); return false end
  local session, project = current_session(), bridge()
  if session then project_steps.cancel(session) end
  if session and session.config.__zigphony and project then
    if type(project.restart) ~= 'function' then notify('Für den Neustart Zigphony aktualisieren; Space Gq beendet die Sitzung.'); return false end
    local value = state()
    local visible = value.visible
    local accepted, error = project.restart({ before_start = function()
      value.intent = value.intent + 1; value.visible = visible
    end })
    if not accepted then notify(error) end
    return accepted
  end
  if session then dap.restart() else dap.run_last() end
  return true
end
function M.disconnect()
  local session = current_session()
  if not session then notify('Keine Debug-Sitzung aktiv.'); return false end
  project_steps.cancel(session)
  dap.disconnect()
  return true
end

function M.open()
  if not ui then pcall(require, 'dapui') end
  if not ui then notify('Die Debug-Fenster sind noch nicht eingerichtet.'); return false end
  local session = current_session()
  local owner = session and session_tabs[session.id]
  if session and (not owner or not vim.api.nvim_tabpage_is_valid(owner)) then
    owner = vim.api.nvim_get_current_tabpage(); session_tabs[session.id] = owner
  end
  if owner and vim.api.nvim_tabpage_is_valid(owner) and owner ~= vim.api.nvim_get_current_tabpage() then
    vim.api.nvim_set_current_tabpage(owner)
  end
  local value = state(); value.intent = value.intent + 1; value.visible = true
  value.layout = value.layout or workspace.capture(vim.api.nvim_get_current_tabpage())
  ui.open(); refresh_keys()
end
function M.close()
  if not ui then pcall(require, 'dapui') end
  if not ui then return false end
  local session = current_session()
  local owner = session and session_tabs[session.id]
  local value = state(owner and vim.api.nvim_tabpage_is_valid(owner) and owner or nil)
  value.intent = value.intent + 1; value.visible = false
  ui.close(); refresh_keys()
  local tab = owner and vim.api.nvim_tabpage_is_valid(owner) and owner or vim.api.nvim_get_current_tabpage()
  layout_closed(tab)
  workspace.restore(value.layout, tab)
  if not value.origin then value.layout = nil end
end

local function suitable(window, buffer)
  if not window or not vim.api.nvim_win_is_valid(window) then return false end
  if vim.api.nvim_win_get_config(window).relative ~= '' then return false end
  local shown = vim.api.nvim_win_get_buf(window)
  return vim.bo[shown].buftype == '' and
    (shown == buffer or not vim.wo[window].winfixbuf and not vim.bo[shown].modified)
end

local function source_gutter(window)
  if not next(dap.sessions()) then return window end
  local previous = vim.wo[window].signcolumn
  if not gutters[window] and (previous == 'yes' or previous == 'yes:1' or previous == 'auto' or previous == 'auto:1') then
    gutters[window] = previous; vim.wo[window].signcolumn = 'yes:2'
  end
  return window
end

---Select one reusable source window without replacing protected or dirty buffers.
function M.source_window(buffer)
  local value, tab = state()
  local windows = vim.api.nvim_tabpage_list_wins(tab)
  if buffer then
    for _, window in ipairs(windows) do
      if suitable(window, buffer) and vim.api.nvim_win_get_buf(window) == buffer then
        value.source = window; return source_gutter(window)
      end
    end
  end
  if suitable(value.source, buffer) then return source_gutter(value.source) end
  local current = vim.api.nvim_get_current_win()
  if suitable(current, buffer) then value.source = current; return source_gutter(current) end
  for _, window in ipairs(windows) do
    if suitable(window, buffer) then value.source = window; return source_gutter(window) end
  end
  -- The last source window may have been closed with its DocPair. Recreate
  -- the editor area before restoring the debugger's surrounding layouts.
  local restore_gui = false
  if ui then
    for _, window in ipairs(windows) do
      if vim.api.nvim_win_get_config(window).relative == '' and debugger_buffer(vim.api.nvim_win_get_buf(window)) then restore_gui = true; break end
    end
  end
  if restore_gui then ui.close() end
  vim.cmd('keepalt keepjumps topleft vnew')
  value.source = vim.api.nvim_get_current_win()
  if restore_gui then ui.open() end
  return source_gutter(value.source)
end

---nvim-dap's documented switchbuf callback: keep control focus, reveal real source.
function M.show_source(buffer, line, column)
  local session = current_session()
  -- Source replies may arrive after terminate/disconnect. They no longer own
  -- the editor once the session has ended.
  if not session or session.closed or ended[session.id] then return end
  local current = vim.api.nvim_get_current_win()
  local target = M.source_window(buffer)
  if vim.api.nvim_win_get_buf(target) ~= buffer then vim.api.nvim_win_set_buf(target, buffer) end
  line = math.max(1, math.min(line, vim.api.nvim_buf_line_count(buffer)))
  local text = vim.api.nvim_buf_get_lines(buffer, line - 1, line, false)[1] or ''
  vim.api.nvim_win_set_cursor(target, { line, math.max(0, math.min(column - 1, #text)) })
  if vim.api.nvim_win_is_valid(current) then vim.api.nvim_set_current_win(current) end
end

local function restore_source(value, tab)
  local origin = value.origin
  value.origin = nil
  if not origin or not vim.api.nvim_buf_is_valid(origin.buffer) then return end
  local function usable(window)
    return suitable(window, origin.buffer) and vim.api.nvim_win_get_tabpage(window) == tab
  end
  local target = usable(origin.window) and origin.window or usable(value.source) and value.source
  if not target then return end
  local focus = vim.api.nvim_get_current_win()
  local focus_buffer = vim.api.nvim_win_get_buf(focus)
  local return_focus = vim.api.nvim_get_current_tabpage() == tab and
    (focus == target or debugger_buffer(focus_buffer) or vim.bo[focus_buffer].filetype == 'zigphony')
  if vim.api.nvim_win_get_buf(target) ~= origin.buffer then
    vim.api.nvim_win_set_buf(target, origin.buffer)
  end
  vim.api.nvim_win_call(target, function() vim.fn.winrestview(origin.view) end)
  value.source = target
  if return_focus then vim.api.nvim_set_current_win(target) end
  return target
end

local function signs()
  vim.api.nvim_set_hl(0, 'VimphonyDebugLine', { default = true, link = 'Visual' })
  local definitions = {
    DapBreakpoint = { text = '●', texthl = 'DiagnosticError' },
    DapBreakpointCondition = { text = '◆', texthl = 'DiagnosticWarn' },
    DapBreakpointRejected = { text = '○', texthl = 'DiagnosticError' },
    DapLogPoint = { text = '◆', texthl = 'DiagnosticInfo' },
    DapStopped = { text = '▶', texthl = 'DiagnosticWarn', linehl = 'VimphonyDebugLine' },
  }
  local stock = { DapBreakpoint = 'B', DapBreakpointCondition = 'C',
    DapBreakpointRejected = 'R', DapLogPoint = 'L', DapStopped = '→' }
  for name, definition in pairs(definitions) do
    local existing = vim.fn.sign_getdefined(name)[1]
    local is_default = existing and vim.trim(existing.text or '') == stock[name]
      and existing.texthl == 'SignColumn'
      and (existing.linehl or '') == (name == 'DapStopped' and 'debugPC' or '')
      and (existing.numhl or '') == ''
    if not existing or is_default then vim.fn.sign_define(name, definition) end
  end
end

function M.available(buffer)
  if not dap then return false end
  return dap.session() ~= nil or next(dap.sessions()) ~= nil or preparing() ~= nil or
    debugger_buffer(buffer) or
    vim.bo[buffer].filetype == 'zigphony' and bridge() ~= nil or
    dap.configurations[vim.bo[buffer].filetype] ~= nil
end

---Allow a project inspector to use the same pre-debug width snapshot.
function M.workspace_size(window)
  if not window or not vim.api.nvim_win_is_valid(window) then return end
  local value = state(vim.api.nvim_win_get_tabpage(window))
  local size = value.layout and value.layout.sizes[window]
  return size and size.width, size and size.height
end

function M.setup(value)
  dap = value
  project_steps = require('config.debug_project').new(dap, {
    command = M.command, notify = notify, refresh = function() refresh_toolbar() end,
    root = function(session)
      local project = bridge()
      local status = project and project.status()
      if session.config.__zigphony and status and status.session_id == session.id then return status.root end
    end,
  })
  if dap.defaults.fallback.switchbuf == nil then dap.defaults.fallback.switchbuf = M.show_source end
  signs()
  local group = vim.api.nvim_create_augroup('VimphonyDebugControls', { clear = true })
  vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = function()
    signs(); require('config.debug_toolbar').colors(); refresh_toolbar()
  end })
  local function session_changed(_, session)
    if vim.in_fast_event() then
      vim.schedule(function() session_changed(nil, session) end)
      return
    end
    if session and dap.sessions()[session.id] == session then
      session_tabs[session.id] = session_tabs[session.id] or vim.api.nvim_get_current_tabpage()
      remember_source(session_tabs[session.id])
    end
    for id in pairs(session_tabs) do
      if not dap.sessions()[id] then
        project_steps.cancel({ id = id })
        finish_gui({ id = id })
        session_tabs[id], ended[id], inflight[id] = nil, nil, nil
      end
    end
    if not next(dap.sessions()) then
      for window, previous in pairs(gutters) do
        if vim.api.nvim_win_is_valid(window) and vim.wo[window].signcolumn == 'yes:2' then vim.wo[window].signcolumn = previous end
        gutters[window] = nil
      end
    end
    refresh_keys()
    refresh_toolbar()
  end
  dap.listeners.on_session.vimphony_controls = session_changed
  local function continued(session)
    local request = inflight[session.id]
    if request and request.action == 'continue' then
      inflight[session.id] = nil
    end
    refresh_toolbar()
  end
  dap.listeners.after.event_continued.vimphony_controls = function(session) continued(session) end
  dap.listeners.after.continue.vimphony_controls = continued
  dap.listeners.after.stackTrace.vimphony_controls = function(session, error)
    if session.stopped_thread_id then inflight[session.id] = nil end
    if error then project_steps.failed(session, error) else project_steps.stack(session) end
    refresh_toolbar()
  end
  dap.listeners.before.event_stopped = dap.listeners.before.event_stopped or {}
  dap.listeners.before.event_stopped.vimphony_controls = function(session, body) project_steps.stopped(session, body) end
  dap.listeners.after.event_capabilities = dap.listeners.after.event_capabilities or {}
  dap.listeners.after.event_capabilities.vimphony_controls = function() refresh_toolbar() end
  for _, request in ipairs({ 'next', 'stepOut' }) do
    dap.listeners.after[request] = dap.listeners.after[request] or {}
    dap.listeners.after[request].vimphony_project = function(session, error)
      if error then inflight[session.id] = nil; project_steps.failed(session, error); refresh_toolbar() end
    end
  end
end

finish_gui = function(session)
  local tab = session_tabs[session.id]
  if not tab then return end
  project_steps.cancel(session)
  ended[session.id] = true
  local value = state(tab)
  local intent = value.intent
  local origin = value.origin
  vim.schedule(function()
    if not vim.api.nvim_tabpage_is_valid(tab) then tabs[tab] = nil; return end
    for id in pairs(dap.sessions()) do if session_tabs[id] == tab and not ended[id] then return end end
    if value.intent == intent then
      -- dap-ui stores actual window handles, so it can close the owning tab
      -- without selecting it. A background exit must not leave orphan panes.
      -- Do not close a different, still live session's shared GUI.
      local other_live = false
      for id in pairs(dap.sessions()) do
        if session_tabs[id] ~= tab and not ended[id] then other_live = true end
      end
      if ui and not other_live then ui.close() end
      value.visible = nil
    end
    -- Restore only after the final session has really closed, never during an
    -- exit event while a new session or restart may still be taking over.
    for id in pairs(dap.sessions()) do if session_tabs[id] == tab then return end end
    if value.origin == origin then
      layout_closed(tab)
      local snapshot = value.layout
      local target = restore_source(value, tab)
      local replacements = origin and target and { [origin.window] = target } or nil
      value.layout = nil
      workspace.restore(snapshot, tab, replacements)
      if target then vim.api.nvim_win_call(target, function() vim.fn.winrestview(origin.view) end) end
      -- dap-ui and inspector resize callbacks are scheduled too. Apply once
      -- more after that queue, unless a new session has acquired the workspace.
      vim.schedule(function()
        if value.origin == nil and value.layout == nil then workspace.restore(snapshot, tab, replacements) end
      end)
    end
    refresh_keys()
  end)
end

function M.setup_ui(value)
  ui = value
  dap.listeners.after.event_initialized.dapui_config = function(session)
    local tab = session_tabs[session.id] or vim.api.nvim_get_current_tabpage()
    session_tabs[session.id] = tab
    local value = state(tab)
    if value.visible ~= false and vim.api.nvim_get_current_tabpage() == tab then ui.open() end
    refresh_keys()
  end
  dap.listeners.before.event_terminated.dapui_config = finish_gui
  dap.listeners.before.event_exited.dapui_config = finish_gui
  -- The pinned dap-ui toolbar dispatches through this table. Keep the bindings
  -- scoped to its buttons; nvim-dap's public functions are never replaced.
  if type(_G._dapui) == 'table' then
    _G._dapui.play = M.play
    _G._dapui.step_over, _G._dapui.step_into, _G._dapui.step_out = M.step_over, M.step_into, M.step_out
    _G._dapui.step_back = M.step_back
    _G._dapui.run_last, _G._dapui.terminate = M.restart, M.stop
    _G._dapui.project_step, _G._dapui.disconnect = M.project_step, M.disconnect
  end
  refresh_toolbar = require('config.debug_toolbar').install(dap, {
    project_active = project_steps.active, preparing = preparing,
    inflight = function(session) return session and inflight[session.id] ~= nil end,
  })
end

return M
