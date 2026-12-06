-- Real locked dap/dap-ui/nio, with deliberately ambiguous saved console names.
local root=assert(vim.env.VIMPHONY_TEST_ROOT)
local plugins=assert(vim.env.VIMPHONY_TEST_PLUGINS)
vim.opt.rtp:prepend(root)
for _,name in ipairs({'nvim-dap','nvim-dap-ui','nvim-nio'}) do vim.opt.rtp:append(plugins..'/'..name) end
vim.o.columns=160;vim.o.lines=50
local report={ok=false,checks={},nvim=tostring(vim.version())}
local function check(name,value)assert(value,name);report.checks[#report.checks+1]=name end
local ok,failure=xpcall(function()
  local dap=require('dap')
  local controls=require('config.debug_controls')
  controls.setup(dap)
  local gui=require('dapui')
  local spec=assert(loadfile(root..'/lua/plugins/nvim-dap.lua'))()
  spec[2].config()
  local source=vim.api.nvim_get_current_buf()
  vim.bo[source].filetype='zig'
  local source_window=vim.api.nvim_get_current_win()
  vim.cmd('vnew');local inspector=vim.api.nvim_get_current_win()
  vim.bo.buftype='nofile';vim.bo.filetype='zigphony';vim.wo.winfixbuf=true
  local inspector_buffer=vim.api.nvim_get_current_buf()
  local saved={}
  for i=1,2 do
    local buf=vim.api.nvim_create_buf(false,true)
    vim.api.nvim_buf_set_name(buf,'[dap-repl-saved-'..i..']')
    vim.bo[buf].filetype='dap-repl';vim.api.nvim_buf_set_lines(buf,0,-1,false,{'saved '..i})
    saved[#saved+1]=buf
  end
  check('the legacy name lookup really is ambiguous',vim.fn.bufnr('dap-repl')==-1)
  controls.open()
  local repl=gui.elements.vimphony_repl
  check('the configured REPL is the public Vimphony custom element',repl~=nil)
  local active=repl.buffer()
  check('ambiguous old names still yield the actual valid REPL ID',vim.api.nvim_buf_is_valid(active) and vim.bo[active].filetype=='dap-repl' and vim.fn.bufnr('dap-repl')==-1)
  local function panels()
    local count,seen=0,{}
    for _,win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      local buf=vim.api.nvim_win_get_buf(win)
      if vim.bo[buf].filetype:match('^dapui_') or buf==active then count=count+1;seen[buf]=true end
    end
    return count,vim.tbl_count(seen)
  end
  local count,unique=panels()
  check('all six debugger panels are unique',count==6 and unique==6)
  check('the source window retains its original buffer',vim.api.nvim_win_get_buf(source_window)==source)
  check('a protected Inspector retains buffer and winfixbuf',vim.api.nvim_win_get_buf(inspector)==inspector_buffer and vim.wo[inspector].winfixbuf)
  local kept=true
  for i,buf in ipairs(saved) do kept=kept and vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_buf_get_lines(buf,0,1,false)[1]=='saved '..i end
  check('old matching user buffers are retained unchanged',kept)
  gui.close()
  local before=vim.api.nvim_get_current_win()
  local buf,manual=dap.repl.open()
  check('the pane uses the exact buffer returned by dap.repl.open',buf==active)
  repl.buffer()
  check('a manually opened REPL window is not closed by lookup',vim.api.nvim_win_is_valid(manual) and vim.api.nvim_win_get_buf(manual)==active)
  vim.api.nvim_win_close(manual,true);vim.api.nvim_set_current_win(before)
  vim.api.nvim_buf_set_name(active,'[console-renamed-by-user]')
  check('a renamed live REPL still resolves by ID',repl.buffer()==active)
  for i=1,8 do controls.open();controls.open();gui.close() end
  controls.open();count,unique=panels()
  check('eight repeated Hide/Show cycles retain six unique panels',count==6 and unique==6)
  gui.close();vim.api.nvim_buf_delete(active,{force=true})
  local workspace=require('config.debug_workspace')
  local layout=workspace.capture(vim.api.nvim_get_current_tabpage())
  active=repl.buffer()
  check('a wiped hidden REPL is recreated with a new valid ID',active~=buf and vim.api.nvim_buf_is_valid(active))
  check('resolving a new hidden REPL preserves all original split dimensions',vim.deep_equal(layout.sizes,workspace.capture(vim.api.nvim_get_current_tabpage()).sizes))
  controls.open();count,unique=panels()
  check('reopening after a wipe recreates exactly six panels',count==6 and unique==6)
  gui.close();vim.api.nvim_buf_delete(active,{unload=true})
  active=repl.buffer()
  check('an unloaded hidden REPL is reloaded before use',vim.api.nvim_buf_is_loaded(active))
  controls.open();count,unique=panels()
  check('reopening after unload retains six panels',count==6 and unique==6)
  check('no invalid-buffer callback error was recorded',vim.v.errmsg=='')
  gui.close()
end,debug.traceback)
report.ok=ok;report.error=not ok and failure or nil
vim.fn.writefile({vim.json.encode(report)},assert(vim.env.VIMPHONY_TEST_REPORT))
if not ok then error(failure)end
vim.cmd('qa!')
