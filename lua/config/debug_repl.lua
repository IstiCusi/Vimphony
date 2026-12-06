-- Use nvim-dap's returned buffer ID. Names are not unique after restored sessions.
local M = {}
local element_name = 'vimphony_repl'

---Register the integrated REPL through dap-ui's public element API.
---The normal dap.repl functions and existing user buffers remain untouched.
---@param dap table Loaded nvim-dap module.
---@param gui table Loaded nvim-dap-ui module, before gui.setup().
---@return string element_name Layout/control element identifier.
function M.register(dap, gui)
  if gui.elements[element_name] then return element_name end
  local cached
  local function buffer()
    if cached and vim.api.nvim_buf_is_valid(cached) and vim.api.nvim_buf_is_loaded(cached) then return cached end
    local current = vim.api.nvim_get_current_win()
    local tab=vim.api.nvim_get_current_tabpage()
    local workspace=require('config.debug_workspace')
    local layout=workspace.capture(tab)
    local existing = {}
    for _,win in ipairs(vim.api.nvim_list_wins()) do existing[win] = true end
    local ok, buf, window = pcall(dap.repl.open, {}, 'keepalt keepjumps belowright 1split')
    if ok and type(buf)=='number' and vim.api.nvim_buf_is_valid(buf) then
      cached = buf
      -- Only close the temporary window created by this call. A manually opened
      -- REPL, another tab and the caller's protected Inspector are retained.
      if window and not existing[window] and vim.api.nvim_win_is_valid(window)
        and vim.api.nvim_win_get_buf(window)==buf then
        vim.api.nvim_win_close(window,true)
        workspace.restore(layout,tab)
      end
    end
    if vim.api.nvim_win_is_valid(current) then vim.api.nvim_set_current_win(current) end
    if not ok then error('Vimphony: Debug-Konsole konnte nicht geöffnet werden: '..tostring(buf),0) end
    if not cached then error('Vimphony: nvim-dap hat keine gültige Debug-Konsole geliefert.',0) end
    return cached
  end
  gui.register_element(element_name,{
    buffer=buffer,render=function()end,
    float_defaults=function()return {width=80,height=20,enter=true}end,
  })
  return element_name
end

return M
