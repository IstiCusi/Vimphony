-- Neovim window/layout tests plus deterministic DAP event and capability tests.
local root = vim.env.VIMPHONY_TEST_ROOT or vim.fn.getcwd()
vim.opt.rtp:prepend(root)
local report = { ok = false, checks = {}, nvim = tostring(vim.version()) }
local function check(name, value) assert(value, name); report.checks[#report.checks + 1] = name end
local ok, failure = xpcall(function()
  vim.o.columns, vim.o.lines = 160, 50
  vim.cmd('vnew'); local source = vim.api.nvim_get_current_win()
  vim.cmd('rightbelow vnew'); local inspector = vim.api.nvim_get_current_win()
  vim.wo[inspector].winfixwidth = true; vim.api.nvim_win_set_width(inspector, 47)
  local tab = vim.api.nvim_get_current_tabpage()
  local workspace = require('config.debug_workspace')
  local saved = workspace.capture(tab)
  local before = { vim.api.nvim_win_get_width(source), vim.api.nvim_win_get_width(inspector), vim.api.nvim_win_get_height(source) }
  vim.api.nvim_set_current_win(source); vim.cmd('leftabove 24vnew'); local scopes = vim.api.nvim_get_current_win()
  vim.cmd('botright 9new'); local console = vim.api.nvim_get_current_win()
  vim.api.nvim_win_close(console, true); vim.api.nvim_win_close(scopes, true)
  vim.api.nvim_win_set_width(inspector, 80)
  check('native split restoration restores an unequal source/inspector layout', workspace.restore(saved, tab) and
    vim.deep_equal(before, { vim.api.nvim_win_get_width(source), vim.api.nvim_win_get_width(inspector), vim.api.nvim_win_get_height(source) }))
  vim.cmd('new'); local extra = vim.api.nvim_get_current_win()
  check('a newly opened workspace pane is preserved', not workspace.restore(saved, tab) and vim.api.nvim_win_is_valid(extra))
  vim.api.nvim_win_close(extra, true)
  check('restoration works after returning to the original split tree', workspace.restore(saved, tab))
  vim.cmd('tabnew'); local other_tab = vim.api.nvim_get_current_tabpage(); local other_win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_width(inspector, 75)
  check('restoring another tab keeps current tab and focus', workspace.restore(saved, tab) and vim.api.nvim_get_current_tabpage() == other_tab and vim.api.nvim_get_current_win() == other_win)

  vim.cmd('tabnew'); local identity_tab = vim.api.nvim_get_current_tabpage()
  vim.cmd('rightbelow vnew'); local detail = vim.api.nvim_get_current_win()
  vim.w[detail].vimphony_workspace_key = 'test:inspector-details'
  vim.api.nvim_win_set_width(detail, 39)
  local identity_snapshot = workspace.capture(identity_tab)
  vim.api.nvim_win_close(detail, true); vim.cmd('rightbelow vnew')
  local recreated = vim.api.nvim_get_current_win()
  vim.w[recreated].vimphony_workspace_key = 'test:inspector-details'
  check('a compact inspector can recreate its pane without losing the saved size', workspace.restore(identity_snapshot, identity_tab) and vim.api.nvim_win_get_width(recreated) == 39)
  vim.w[recreated].vimphony_workspace_key = 'a different pane'
  check('an unrelated replacement pane is never mistaken for the inspector', not workspace.restore(identity_snapshot, identity_tab))

  local directory = vim.fn.tempname() .. '/Projekt Ä mit Leerzeichen'
  vim.fn.mkdir(directory, 'p'); vim.fn.writefile({}, directory .. '/build.zig')
  local main = directory .. '/src/main.zig'; vim.fn.mkdir(directory .. '/src', 'p'); vim.fn.writefile({}, main)
  local function frame(path, line) return { id = (line or 1), line = line or 1, source = { path = path } } end
  local function fixture(frames)
    local requests, messages = {}, {}
    local session = { id = 1, initialized = true, stopped_thread_id = 7, config = { cwd = directory, program = directory .. '/zig-out/bin/demo' },
      threads = { [7] = { frames = frames } }, current_frame = frames[1], capabilities = {} }
    local current, sessions = session, { [1] = session }
    local dap = { session = function() return current end, sessions = function() return sessions end }
    local project = require('config.debug_project').new(dap, {
      root = function() end, refresh = function() end,
      notify = function(message) messages[#messages + 1] = message end,
      command = function(action) requests[#requests + 1] = action; return true end,
    })
    local start = project.start
    project.start = function(value)
      local accepted = start(value)
      vim.wait(5, function() return false end, 1)
      return accepted
    end
    local function stopped(next_frames, reason, thread)
      project.stopped(session, { reason = reason or 'step', threadId = thread or 7 })
      session.stopped_thread_id = thread or 7
      session.threads[session.stopped_thread_id] = { frames = next_frames }
      session.current_frame = next_frames[1]
      project.stack(session)
      vim.wait(5, function() return false end, 1)
    end
    return { project = project, session = session, requests = requests, messages = messages, stopped = stopped,
      switch = function(value) current = value end, sessions = sessions }
  end
  do
    local f = fixture({ frame(main, 10) }); f.project.start(f.session)
    check('project action in own code performs one forward step', vim.deep_equal(f.requests, { 'step_over' }))
    f.stopped({ frame(main, 11) })
    check('the next project line ends the operation', not f.project.active(f.session) and #f.requests == 1)
    check('the completion message names the reached source location', f.messages[#f.messages]:find('src/main.zig:11', 1, true) ~= nil)
  end
  do
    local f = fixture({ frame('/zig/lib/std/debug.zig', 20), frame('/zig/lib/std/io.zig', 30), frame(main, 12) })
    f.project.start(f.session)
    f.stopped({ frame('/zig/lib/std/io.zig', 31), frame(main, 12) })
    f.stopped({ frame(main, 13) })
    check('two external callers unwind to a real project line', vim.deep_equal(f.requests, { 'step_out', 'step_out' }) and not f.project.active(f.session))
  end
  do
    local f = fixture({ frame(main, 10) }); f.project.start(f.session)
    f.stopped({ frame('/zig/lib/std/foo.zig', 1), frame(main, 10) }, 'breakpoint')
    check('a user breakpoint interrupts automatic project stepping', not f.project.active(f.session) and #f.requests == 1)
  end
  do
    local f = fixture({ frame(main, 10) }); f.project.start(f.session)
    f.stopped({ frame('/zig/lib/std/foo.zig', 1), frame(main, 10) }, 'exception')
    check('an exception is never skipped', not f.project.active(f.session) and #f.requests == 1)
  end
  do
    local f = fixture({ frame('/zig/lib/std/start.zig', 1) }); f.project.start(f.session)
    check('no project caller leaves the program paused without running blindly', #f.requests == 0 and not f.project.active(f.session) and f.messages[#f.messages]:find('Kein Projekt%-Aufrufer') ~= nil)
  end
  do
    local f = fixture({ frame(main, 10) }); f.project.start(f.session); f.project.cancel(f.session)
    f.stopped({ frame('/zig/lib/std/foo.zig', 1), frame(main, 10) })
    check('Stop or a manual action cancels queued continuation', #f.requests == 1 and not f.project.active(f.session))
  end
  do
    local f = fixture({ frame(main, 10) }); f.project.start(f.session); f.project.start(f.session)
    check('repeated project-step commands never duplicate requests', #f.requests == 1)
    f.project.cancel(f.session)
  end
  do
    local f = fixture({ frame(main, 10) }); f.project.start(f.session)
    f.session.closed = true; f.sessions[1] = nil
    f.stopped({ frame('/zig/lib/std/foo.zig', 1), frame(main, 10) })
    check('a late stack response cannot continue a closed session', #f.requests == 1)
    f.project.cancel(f.session)
  end
  do
    local f = fixture({ frame(main, 10) }); f.project.start(f.session); f.switch({ id = 2 })
    f.stopped({ frame('/zig/lib/std/foo.zig', 1), frame(main, 10) })
    check('a selected second session is never stepped by an old callback', #f.requests == 1)
    f.project.cancel(f.session)
  end
  do
    local frames = { frame('/zig/lib/std/foo.zig', 1), frame(main, 10) }
    local f = fixture(frames); f.project.start(f.session)
    for _ = 1, 33 do f.stopped(frames) end
    check('the external unwind is bounded to 32 requests', #f.requests == 32 and not f.project.active(f.session))
  end
  do
    local f = fixture({ frame(directory .. '/.zig-cache/generated.zig', 1), frame(main, 10) })
    f.project.start(f.session)
    check('generated cache files are not project source', f.requests[1] == 'step_out')
    f.stopped({ frame(main, 11) })
  end
  do
    local f = fixture({ frame(directory .. '-sibling/main.zig', 1), frame(main, 10) }); f.project.start(f.session)
    check('a matching path prefix outside the project is excluded', f.requests[1] == 'step_out')
    f.project.cancel(f.session)
  end
  do
    local f = fixture({ frame('src/main.zig', 10) }); f.project.start(f.session)
    check('relative source paths resolve against the session working directory', f.requests[1] == 'step_over')
    f.project.cancel(f.session)
  end
  do
    local timers, defer = {}, vim.defer_fn
    vim.defer_fn = function(callback, delay) timers[#timers + 1] = callback; return defer(callback, delay) end
    local f = fixture({ frame(main, 10) }); f.project.start(f.session); f.session.stopped_thread_id = nil
    timers[1](); vim.defer_fn = defer
    check('the time limit requests Pause for an outstanding external step', #f.requests == 2 and f.requests[2] == 'pause' and not f.project.active(f.session))
  end
  do
    local f = fixture({ frame(main, 10) }); f.project.start(f.session)
    f.project.stack(f.session)
    vim.wait(5, function() return false end, 1)
    check('an unrelated stack refresh cannot finish an outstanding step', f.project.active(f.session) and #f.requests == 1)
    f.stopped({ frame(main, 11) })
    check('the real stopped event still completes after an unrelated refresh', not f.project.active(f.session))
  end
  do
    local f = fixture({ frame(main, 10) }); f.project.start(f.session)
    f.project.failed(f.session, { message = 'stepOut rejected' })
    f.stopped({ frame('/zig/lib/std/foo.zig', 1), frame(main, 10) })
    check('an adapter error cancels further automatic commands', #f.requests == 1 and not f.project.active(f.session) and f.messages[#f.messages]:find('stepOut rejected', 1, true) ~= nil)
  end
  do
    local f = fixture({ frame(main, 10) }); f.project.start(f.session)
    f.project.stopped(f.session, { reason = 'step', threadId = 7 })
    f.session.threads[7].frames = { frame('/zig/lib/std/foo.zig', 1), frame(main, 10) }
    f.project.stack(f.session)
    f.project.cancel(f.session)
    f.project.start(f.session)
    check('an old queued continuation cannot cancel a new operation in the same session', #f.requests == 2 and f.project.active(f.session))
    f.stopped({ frame(main, 11) })
  end
  do
    local f = fixture({ frame(main, 10) }); f.project.start(f.session)
    f.stopped({ frame('/zig/lib/std/foo.zig', 1), frame(main, 10) }, 'step', 8)
    check('a different stopped thread cancels the operation', #f.requests == 1 and not f.project.active(f.session))
  end
  do
    local outside = vim.fn.tempname() .. '.zig'; vim.fn.writefile({}, outside)
    assert(vim.uv.fs_symlink(outside, directory .. '/external.zig'))
    local f = fixture({ frame(directory .. '/external.zig', 1), frame(main, 10) }); f.project.start(f.session)
    check('a symlink into an external library is excluded from project source', f.requests[1] == 'step_out')
    f.project.cancel(f.session)
  end
  do
    local f = fixture({ frame(vim.uri_from_fname(main), 10) }); f.project.start(f.session)
    check('file URI sources retain Unicode project-path identity', f.requests[1] == 'step_over')
    f.project.cancel(f.session)
  end

  local controls = { refresh_control_panel = function() end }
  package.loaded['dapui.controls'] = controls
  package.loaded['dapui.config'] = { controls = { icons = { play = '▶', pause = 'Ⅱ', step_into = '↓', step_over = '↷', step_out = '↑', step_back = '↶', run_last = '↻', terminate = '■', disconnect = '×' } } }
  _G._dapui = {}
  local session = { initialized = true, stopped_thread_id = 1, capabilities = {} }
  require('config.debug_toolbar').install({ session = function() return session end }, {
    project_active = function() return false end, preparing = function() return false end, inflight = function() return false end,
  })
  local function contains(bar, group, callback, icon)
    return bar:find('%%#' .. group .. '#%%0@v:lua%._dapui%.' .. callback .. '@' .. icon, 1) ~= nil
  end
  local bar = controls.controls(true)
  check('Stop has an active red highlight while paused', contains(bar, 'VimphonyDebugStop', 'terminate', '■'))
  check('Disconnect has an active red highlight while paused', contains(bar, 'VimphonyDebugStop', 'disconnect', '×'))
  check('unsupported reverse stepping is gray and has no action callback', contains(bar, 'VimphonyDebugDisabled', 'unavailable', '↶'))
  session.capabilities.supportsStepBack = true; bar = controls.controls(true)
  check('a capable adapter exposes an enabled reverse-step button', contains(bar, 'VimphonyDebugAction', 'step_back', '↶'))
  check('the project-step button has its own symbol and visible label', contains(bar, 'VimphonyDebugAction', 'project_step', '⇥ Projekt'))
  session.stopped_thread_id = nil; bar = controls.controls(false)
  check('step buttons are gray while the program runs', contains(bar, 'VimphonyDebugDisabledNC', 'unavailable', '↶') and contains(bar, 'VimphonyDebugDisabledNC', 'unavailable', '↓'))
  check('Stop remains active while the program runs', contains(bar, 'VimphonyDebugStopNC', 'terminate', '■'))
  check('the running program exposes Pause', contains(bar, 'VimphonyDebugActionNC', 'play', 'Ⅱ'))
  session = nil; bar = controls.controls(true)
  check('Stop is gray when no debug session exists', contains(bar, 'VimphonyDebugDisabled', 'unavailable', '■'))
  check('disabled and active stop colors differ', vim.api.nvim_get_hl(0, { name = 'VimphonyDebugDisabled', link = false }).fg ~= vim.api.nvim_get_hl(0, { name = 'VimphonyDebugStop', link = false }).fg)
  report.ok = true
end, debug.traceback)
if not ok then report.error = tostring(failure) end
local output = vim.env.VIMPHONY_TEST_REPORT or '/tmp/vimphony-debug-project.json'
vim.fn.writefile({ vim.json.encode(report) }, output)
if not ok then vim.api.nvim_err_writeln(tostring(failure)); vim.cmd('cquit 1') end
print('PASS ' .. #report.checks .. ' project-step, toolbar and workspace checks')
