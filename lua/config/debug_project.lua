-- A bounded DAP operation: step once in the project, or unwind external callers.
-- This uses the adapter's real stack and never creates or replaces breakpoints.
local M = {}

local function absolute(path, cwd)
  if type(path) ~= 'string' or path == '' or path:find('${', 1, true) then return end
  if path:match('^file:') then
    local ok, value = pcall(vim.uri_to_fname, path)
    if not ok then return end
    path = value
  end
  local is_absolute = path:sub(1, 1) == '/' or path:match('^%a:[/\\]') or path:match('^[/\\][/\\]')
  if not is_absolute then path = cwd .. '/' .. path end
  path = vim.fn.fnamemodify(path, ':p'):gsub('/+$', '')
  return vim.uv.fs_realpath(path) or path
end

function M.new(dap, actions)
  local operations, api = {}, {}
  local function finish(session, message, expected)
    if expected and operations[session.id] ~= expected then return end
    local operation = operations[session.id]
    operations[session.id] = nil
    if operation and operation.timer and not operation.timer:is_closing() then
      operation.timer:stop(); operation.timer:close()
    end
    if message then actions.notify(message) end
    actions.refresh()
  end
  function api.cancel(session)
    if session and operations[session.id] then finish(session) end
  end
  function api.active(session) return session and operations[session.id] ~= nil or false end

  local function root_for(session)
    local cwd = absolute(session.config.cwd, vim.fn.getcwd())
    local root = actions.root(session)
    if not root then
      local start = absolute(session.config.program, cwd or vim.fn.getcwd()) or cwd
      root = start and vim.fs.root(start, { 'build.zig', '.git', 'CMakeLists.txt', 'Cargo.toml', 'pyproject.toml' }) or cwd
    end
    root = absolute(root, cwd or vim.fn.getcwd())
    if root and root ~= '' and root ~= '/' then return root end
  end
  local function source(frame, operation)
    return frame and frame.source and absolute(frame.source.path, operation.cwd)
  end
  local function own(frame, operation)
    local path = source(frame, operation)
    if not path or (frame.line or 0) < 1 or path:sub(1, #operation.root + 1) ~= operation.root .. '/' then return false end
    local relative = path:sub(#operation.root + 2)
    return not relative:match('^%.zig%-cache/') and not relative:match('^zig%-out/') and not relative:match('^%.git/')
  end
  local function frames_for(session)
    local thread = session.threads and session.threads[session.stopped_thread_id]
    return thread and thread.frames or {}
  end
  local function top_frame(session)
    local frames = frames_for(session)
    return frames[1] or session.current_frame
  end
  local function valid(session, operation)
    return operations[session.id] == operation and not session.closed and
      dap.sessions()[session.id] == session and dap.session() == session
  end
  local function issue(session, operation, action)
    if not valid(session, operation) then finish(session, nil, operation); return end
    if operation.steps >= 32 then finish(session, 'Projekt-Schritt nach 32 Rückkehrschritten angehalten.'); return end
    operation.steps = operation.steps + 1
    operation.waiting = true
    operation.got_stop = false
    -- Leave the mapping's numeric count behind. DAP otherwise repeats stepOut
    -- independently of this operation and can skip the intended project line.
    vim.schedule(function()
      if not valid(session, operation) then finish(session, nil, operation); return end
      if not actions.command(action) then finish(session, nil, operation) end
    end)
    actions.refresh()
  end
  local function advance(session, operation)
    if not valid(session, operation) then finish(session, nil, operation); return end
    if session.stopped_thread_id ~= operation.thread then
      finish(session, 'Projekt-Schritt angehalten: Der aktive Thread wurde gewechselt.'); return
    end
    local top = top_frame(session)
    if own(top, operation) then
      local path = source(top, operation):sub(#operation.root + 2)
      finish(session, 'Projektcode erreicht: ' .. path .. ':' .. top.line); return
    end
    local caller = false
    for index, frame in ipairs(frames_for(session)) do
      if index > 1 and own(frame, operation) then caller = true; break end
    end
    if not caller then
      finish(session, 'Kein Projekt-Aufrufer im aktuellen Stack. Der Debugger bleibt angehalten.'); return
    end
    issue(session, operation, 'step_out')
  end

  function api.start(session)
    if api.active(session) then actions.notify('Weiter bis Projektcode läuft bereits.'); return false end
    local root = root_for(session)
    if not root then actions.notify('Projektordner fehlt. In der Debug-Konfiguration cwd auf das Projekt setzen.'); return false end
    local operation = { root = root, cwd = absolute(session.config.cwd, root) or root,
      thread = session.stopped_thread_id, steps = 0 }
    operations[session.id] = operation
    operation.timer = vim.defer_fn(function()
      if operations[session.id] ~= operation then return end
      local running = valid(session, operation) and not session.stopped_thread_id
      finish(session, running and 'Zeitlimit für den Projekt-Schritt erreicht. Pause wird angefordert.' or 'Zeitlimit erreicht. Projekt-Schritt beendet.');
      if running then actions.command('pause') end
    end, 10000)
    actions.notify('Weiter bis Projektcode. Space Gq beendet den Debug-Lauf.')
    if own(top_frame(session), operation) then issue(session, operation, 'step_over')
    else advance(session, operation) end
    return true
  end

  function api.stopped(session, body)
    local operation = operations[session.id]
    if not operation then return end
    if body.reason ~= 'step' or body.threadId and body.threadId ~= operation.thread then
      finish(session, 'Projekt-Schritt unterbrochen: ' .. (body.reason == 'breakpoint' and 'Haltepunkt erreicht.' or
        body.reason == 'exception' and 'Programmfehler erreicht.' or 'Debugger wurde angehalten.'))
    else operation.got_stop = true end
  end
  function api.stack(session)
    local operation = operations[session.id]
    if not operation or not operation.waiting or not operation.got_stop or session.stopped_thread_id ~= operation.thread then return end
    operation.waiting = false
    vim.schedule(function()
      if not valid(session, operation) then finish(session, nil, operation)
      elseif session.stopped_thread_id then advance(session, operation) end
    end)
  end
  function api.failed(session, error)
    if not operations[session.id] then return end
    local text = type(error) == 'table' and error.message or tostring(error)
    finish(session, 'Projekt-Schritt abgebrochen: ' .. (text or 'Der Debugger hat den Befehl abgelehnt.'))
  end
  return api
end

return M
