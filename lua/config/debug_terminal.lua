-- OpenDebugAD7 starts GDB inside nvim-dap's PTY with MI pipes on stdin/stdout.
-- Reassigning that PTY as a new controlling terminal fails on Linux. Keep its
-- existing session and explicitly reconnect only the debuggee's three streams.
local M = {}
local directory=vim.fs.dirname(debug.getinfo(1,'S').source:sub(2))

function M.commands()
  if vim.uv.os_uname().sysname~='Linux' then return {} end
  local python=vim.fn.exepath('python3')
  local helper=vim.fs.joinpath(directory,'debug_terminal.py')
  if python=='' or vim.fn.filereadable(helper)~=1 then
    vim.schedule(function()vim.notify('Vimphony: Für die GDB-Terminalanbindung fehlen python3 oder lua/config/debug_terminal.py.',vim.log.levels.WARN)end)
    return {}
  end
  return {
    {description='Keep the integrated terminal session',text='set inferior-tty',ignoreFailures=false},
    {description='Connect program input and output to the integrated terminal',
      text='set exec-wrapper '..vim.fn.shellescape(python)..' '..vim.fn.shellescape(helper),ignoreFailures=false},
  }
end

return M
