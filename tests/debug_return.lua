-- Source-view lifecycle regression using real Neovim windows. Only DAP event
-- transport is controlled here; the companion UI test uses real GDB/QEMU.
local root = vim.env.VIMPHONY_TEST_ROOT or vim.fn.getcwd()
vim.opt.rtp:prepend(root)
-- The window-lifecycle fixture does not load an installed UI plugin.
package.preload['dapui.controls'] = function() return { refresh_control_panel = function() end } end
package.preload['dapui.config'] = function() return { controls = { icons = {} } } end
_G._dapui = {}
local report = { ok = false, checks = {}, nvim = tostring(vim.version()) }
local function check(name, value) assert(value, name); report.checks[#report.checks + 1] = name end
local ok, failure = xpcall(function()
  local serial = 0
  local function fixture(with_ui)
    vim.cmd('silent! tabonly!')
    vim.cmd('silent! only!')
    vim.wo.winfixbuf = false
    local main = vim.api.nvim_create_buf(true, false)
    serial = serial + 1
    vim.api.nvim_buf_set_name(main, '/tmp/vimphony-return-' .. serial .. '/main.zig')
    local lines = {}; for i = 1, 120 do lines[i] = 'line ' .. i .. string.rep(' padding', 40) end
    vim.api.nvim_buf_set_lines(main, 0, -1, false, lines); vim.bo[main].modified = false; vim.bo[main].filetype = 'zig'
    vim.api.nvim_set_current_buf(main); vim.wo.wrap = false; vim.wo.scrolloff = 0; vim.wo.sidescrolloff = 0
    local window, tab = vim.api.nvim_get_current_win(), vim.api.nvim_get_current_tabpage()
    vim.fn.winrestview({ lnum = 60, col = 40, topline = 45, leftcol = 20 })
    local view = vim.fn.winsaveview()
    local live, current, id = {}, nil, 0
    local dap = { defaults = { fallback = {} }, configurations = { zig = {} },
      listeners = { on_session = {}, before = { event_terminated = {}, event_exited = {} },
        after = { event_continued = {}, continue = {}, stackTrace = {}, event_initialized = {} } },
      sessions = function() return live end, session = function() return current end,
      set_session = function(s) current = s end }
    local controls = assert(loadfile(root .. '/lua/config/debug_controls.lua'))()
    controls.setup(dap)
    local closes = 0
    if with_ui then controls.setup_ui({ open = function() end, close = function() closes = closes + 1 end }) end
    local function start()
      id = id + 1; local session = { id = id, config = { type = 'cppdbg' }, initialized = true, stopped_thread_id = 1 }
      live[id], current = session, session; dap.listeners.on_session.vimphony_controls(nil, session)
      return session
    end
    local function close(session, wait)
      if with_ui then dap.listeners.before.event_terminated.dapui_config(session) end
      live[session.id] = nil; local _, other = next(live); current = other
      dap.listeners.on_session.vimphony_controls(session, other)
      if wait ~= false then vim.wait(30, function() return false end, 2) end
    end
    dap.terminate = function() close(current) end
    local function library(name)
      local buffer = vim.api.nvim_create_buf(true, false)
      vim.api.nvim_buf_set_name(buffer, '/tmp/vimphony-return-' .. serial .. '/std/' .. (name or 'start.zig'))
      vim.api.nvim_buf_set_lines(buffer, 0, -1, false, lines); vim.bo[buffer].modified = false; vim.bo[buffer].filetype = 'zig'
      return buffer
    end
    local function same_view()
      local actual = vim.api.nvim_win_call(window, vim.fn.winsaveview)
      for _, key in ipairs({ 'lnum', 'col', 'topline', 'leftcol' }) do if actual[key] ~= view[key] then return false end end
      return true
    end
    return { main = main, window = window, tab = tab, view = view, controls = controls, dap = dap,
      start = start, close = close, library = library, same_view = same_view,
      closes = function() return closes end }
  end
  do
    local f = fixture(true)
    vim.cmd('vsplit'); local active = vim.api.nvim_get_current_win()
    local helper = f.library('helper.zig'); vim.api.nvim_win_set_buf(active, helper)
    vim.api.nvim_win_set_cursor(active, { 30, 12 })
    local s = f.start(); f.controls.show_source(f.library(), 100, 1); f.close(s)
    check('the active code window is the return target when several sources are open', vim.api.nvim_win_get_buf(active) == helper and vim.api.nvim_win_get_cursor(active)[1] == 30)
  end
  do
    local f = fixture(false); local s = f.start(); s.closed = true
    f.controls.show_source(f.library(), 100, 1)
    check('a closed session still in the DAP registry cannot move the source', vim.api.nvim_win_get_buf(f.window) == f.main and f.same_view())
    f.close(s)
  end
  for _, gui in ipairs({ false, true }) do
    local f = fixture(gui); local s = f.start(); local runtime = f.library()
    f.controls.show_source(runtime, 100, 3)
    check('debugger displays runtime source with GUI=' .. tostring(gui), vim.api.nvim_win_get_buf(f.window) == runtime)
    f.controls.stop()
    check('Stop restores original buffer with GUI=' .. tostring(gui), vim.api.nvim_win_get_buf(f.window) == f.main)
    check('Stop restores line column and viewport with GUI=' .. tostring(gui), f.same_view())
    f.controls.show_source(runtime, 101, 1)
    check('a source reply after session close cannot overwrite the restored editor with GUI=' .. tostring(gui), vim.api.nvim_win_get_buf(f.window) == f.main and f.same_view())
  end
  do
    local f = fixture(true); local s = f.start(); f.controls.show_source(f.library(), 100, 1)
    f.dap.listeners.before.event_exited.dapui_config(s)
    f.controls.close() -- A hide intent changes while the exit callback is queued.
    f.close(s)
    check('changing GUI intent does not suppress source restoration', vim.api.nvim_win_get_buf(f.window) == f.main and f.same_view())
  end
  do
    local f = fixture(true); local s = f.start(); local runtime = f.library(); f.controls.show_source(runtime, 100, 1)
    vim.api.nvim_buf_set_lines(runtime, 0, 1, false, { 'unsaved user edit' })
    f.close(s)
    check('an unsaved intervening buffer is not replaced', vim.api.nvim_win_get_buf(f.window) == runtime and vim.bo[runtime].modified)
    check('unsaved text survives Stop', vim.api.nvim_buf_get_lines(runtime, 0, 1, false)[1] == 'unsaved user edit')
  end
  do
    local f = fixture(true); local s = f.start()
    vim.cmd('vnew'); local protected = vim.api.nvim_get_current_win(); vim.bo.buftype = 'nofile'; vim.bo.filetype = 'zigphony'; vim.wo.winfixbuf = true
    local protected_buf = vim.api.nvim_get_current_buf()
    vim.api.nvim_win_close(f.window, true)
    f.controls.show_source(f.library(), 100, 1); local new_source = vim.fn.bufwinid(vim.fn.bufnr('/tmp/vimphony-return-' .. serial .. '/std/start.zig'))
    f.close(s)
    check('a recreated debug source window restores the original file', vim.api.nvim_win_is_valid(new_source) and vim.api.nvim_win_get_buf(new_source) == f.main)
    check('a protected inspector remains untouched', vim.api.nvim_win_get_buf(protected) == protected_buf and vim.wo[protected].winfixbuf)
  end
  do
    local f = fixture(false); local s = f.start(); f.controls.show_source(f.library(), 100, 1)
    vim.api.nvim_buf_delete(f.main, { force = true }); f.close(s)
    check('a deliberately deleted source buffer is not recreated', not vim.api.nvim_buf_is_valid(f.main))
  end
  do
    local f = fixture(true); local s = f.start(); f.controls.show_source(f.library(), 100, 1)
    vim.cmd('tabnew'); local other = vim.api.nvim_get_current_tabpage(); f.close(s)
    check('background source is restored in its original tab', vim.api.nvim_win_get_buf(f.window) == f.main and f.same_view())
    check('ending a background session does not steal the active tab', vim.api.nvim_get_current_tabpage() == other)
    check('background termination closes the old debug GUI', f.closes() > 0)
  end
  do
    local f = fixture(true); local a = f.start()
    vim.cmd('tabnew'); vim.bo.filetype = 'zig'; local other = vim.api.nvim_get_current_tabpage()
    local b = f.start(); f.close(a)
    check('old background cleanup retains another live session GUI', f.closes() == 0)
    check('old cleanup retains the newer session active tab', vim.api.nvim_get_current_tabpage() == other)
    f.close(b)
  end
  do
    local f = fixture(true); local a = f.start()
    vim.cmd('tabnew'); vim.bo.filetype = 'zig'; local b = f.start()
    vim.api.nvim_set_current_tabpage(f.tab); f.close(a)
    check('cleanup in the old owner tab also retains a foreign live GUI', f.closes() == 0)
    f.close(b)
  end
  do
    local f = fixture(true); local a = f.start(); local b = f.start(); local runtime = f.library(); f.controls.show_source(runtime, 100, 1)
    f.close(a)
    check('ending one of two sessions does not restore too early', vim.api.nvim_win_get_buf(f.window) == runtime)
    f.close(b)
    check('the final session restores the group original', vim.api.nvim_win_get_buf(f.window) == f.main and f.same_view())
  end
  do
    local f = fixture(true); local a = f.start(); local runtime = f.library(); f.controls.show_source(runtime, 100, 1)
    f.close(a, false); local b = f.start(); f.controls.show_source(runtime, 101, 1)
    vim.wait(30, function() return false end, 2)
    check('queued old cleanup cannot overwrite a replacement session', vim.api.nvim_win_get_buf(f.window) == runtime)
    f.close(b)
    check('replacement session still restores the initial source', vim.api.nvim_win_get_buf(f.window) == f.main and f.same_view())
  end
end, debug.traceback)
report.ok = ok; if not ok then report.error = tostring(failure) end
vim.fn.writefile({ vim.json.encode(report) }, vim.env.VIMPHONY_TEST_REPORT or '/tmp/vimphony-debug-return.json')
if not ok then io.stderr:write(tostring(failure) .. '\n'); vim.cmd('cquit 1') else print('PASS ' .. #report.checks .. ' source-return lifecycle checks'); vim.cmd('qa!') end
