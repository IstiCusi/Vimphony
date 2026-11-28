local M = {}

function M.open()
  local source = vim.api.nvim_buf_get_name(0)
  local notes = source ~= "" and vim.fn.fnamemodify(source, ":h")
    .. "/.documented/" .. vim.fn.fnamemodify(source, ":t") .. "_info" or nil
  require("docpair")
  if notes and vim.fn.filereadable(notes) == 1 then
    vim.api.nvim_cmd({ cmd = "Documented", bang = true, args = { source, notes } }, {})
    vim.cmd("DocumentedView notes")
  else
    vim.cmd("Documented!")
  end
end

return M
