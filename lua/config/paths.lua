local M = {}
function M.python_executable()
  local python = vim.env.VIRTUAL_ENV and (vim.env.VIRTUAL_ENV .. "/bin/python") or vim.fn.exepath("python")
  if not python or python == "" then
    python = vim.fn.exepath("python3")
  end
  if python == "" or vim.fn.executable(python) ~= 1 then
    return nil
  end
  return python
end
function M.python(buffer)
  local python = M.python_executable()
  if not python then
    return
  end
  local result = vim
    .system({ python, "-c", "import json,sys;print(json.dumps(sys.path))" }, { text = true })
    :wait()
  if result.code ~= 0 then
    return
  end
  local ok, paths = pcall(vim.json.decode, result.stdout or "")
  if not ok then
    return
  end
  local entries = { "." }
  for _, path in ipairs(paths) do
    if path ~= "" then
      entries[#entries + 1] = vim.fn.escape(path, " ,\\")
    end
  end
  vim.bo[buffer].path = table.concat(entries, ",")
  vim.bo[buffer].suffixesadd = ".py"
end
function M.setup()
  local group = vim.api.nvim_create_augroup("PhononPaths", { clear = true })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "python",
    callback = function(e)
      M.python(e.buf)
    end,
  })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "lua",
    callback = function(e)
      vim.bo[e.buf].path = "./**," .. vim.fn.escape(vim.fn.stdpath("config") .. "/lua/**", " ,\\")
      vim.bo[e.buf].suffixesadd = ".lua,/init.lua"
    end,
  })
end
return M
