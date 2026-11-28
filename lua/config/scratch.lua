local M = {}
function M.setup()
  if vim.fn.argc() ~= 0 then
    return
  end
  vim.api.nvim_cmd({ cmd = "edit", args = { vim.fn.stdpath("config") .. "/SCRATCH.md" } }, {})
  vim.bo.bufhidden = "hide"
  vim.bo.swapfile = false
  -- Preserve unsaved text and its modified flag when leaving the scratch buffer.
  require("keymaps").apply(require("keymaps").scratch, 0)
end
return M
