local M = {}
function M.open()
  local ok, docpair = pcall(require, "docpair")
  if ok and docpair.follow and docpair.follow() then return end
  return require("config.zig_links").open()
end

function M.urls()
  local text = vim.fn.expand("<cfile>")
  -- Public APIs only. <cfile> also understands the user's anyzig:// links.
  local line = vim.api.nvim_get_current_line()
  local column = vim.api.nvim_win_get_cursor(0)[2] + 1
  for first, label, url, last in line:gmatch("()%[([^%]]*)%]%(([^%)]+)%)()") do
    if column >= first and column < last then
      return { url }
    end
  end
  if text ~= "" then
    return { text }
  end
  return {}
end
return M
