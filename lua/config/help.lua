-- Documentation dispatch is independent of when a language server attaches.
local M = {}
local pending, previews = {}, {}
local function notify(message, level)
  vim.notify(message, level or vim.log.levels.INFO, { title = "Documentation" })
end
local function origin()
  local buffer = vim.api.nvim_get_current_buf()
  local position = vim.api.nvim_win_get_cursor(0)
  local tick = vim.api.nvim_buf_get_changedtick(buffer)
  return buffer,
    function()
      return vim.api.nvim_buf_is_valid(buffer)
        and vim.api.nvim_get_current_buf() == buffer
        and vim.api.nvim_buf_get_changedtick(buffer) == tick
        and vim.deep_equal(vim.api.nvim_win_get_cursor(0), position)
    end
end
local function run(buffer, command, options, callback)
  if pending[buffer] then
    pending[buffer]:kill(15)
  end
  local token = {}
  previews[buffer] = nil
  local job
  local ok, err = pcall(function()
    job = vim.system(
      command,
      vim.tbl_extend("force", { text = true, timeout = 5000 }, options or {}),
      function(result)
        vim.schedule(function()
          if pending[buffer] ~= token then
            return
          end
          pending[buffer] = nil
          callback(result)
        end)
      end
    )
  end)
  if not ok then
    notify(tostring(err), vim.log.levels.ERROR)
    return
  end
  token.kill = function(_, signal)
    job:kill(signal)
  end
  pending[buffer] = token
end
local function focus_preview(buffer)
  local preview = previews[buffer]
  if preview and vim.api.nvim_win_is_valid(preview.window) then
    if preview.current() then
      vim.api.nvim_set_current_win(preview.window)
      return true
    end
    vim.api.nvim_win_close(preview.window, true)
  end
end
function M.overview()
  vim.cmd.help("phonon")
end
function M.editor()
  vim.cmd.help()
end
function M.keybindings()
  local modes, local_maps = { "n", "i", "x", "o", "s", "c", "t" }, {}
  for _, mode in ipairs(modes) do
    for _, mapping in ipairs(vim.api.nvim_buf_get_keymap(0, mode)) do
      local_maps[mode .. ":" .. mapping.lhs] = true
    end
  end
  require("telescope.builtin").keymaps({
    modes = modes,
    show_plug = false,
    filter = function(mapping)
      return mapping.buffer ~= 0 or not local_maps[mapping.mode .. ":" .. mapping.lhs]
    end,
  })
end
function M.python()
  if vim.bo.filetype ~= "python" then
    notify("Python documentation is available in Python buffers")
    return
  end
  local buffer, current = origin()
  if focus_preview(buffer) then
    return
  end
  local line = vim.api.nvim_get_current_line()
  local column = vim.api.nvim_win_get_cursor(0)[2] + 1
  local symbol
  for first, token, last in line:gmatch("()([%w_%.]+)()") do
    if column >= first and column < last then
      symbol = token:match("^%.?(.-)%.?$")
      break
    end
  end
  if not symbol or symbol == "" then
    notify("No symbol under the cursor")
    return
  end
  local python = require("config.paths").python_executable()
  if not python then
    notify("No Python interpreter found", vim.log.levels.ERROR)
    return
  end
  local script = vim.fn.stdpath("config") .. "/scripts/python-help.py"
  local payload = {
    symbol = symbol,
    line = vim.api.nvim_win_get_cursor(0)[1],
    source = table.concat(vim.api.nvim_buf_get_lines(buffer, 0, -1, false), "\n"),
  }
  run(
    buffer,
    { python, script },
    { stdin = vim.json.encode(payload), cwd = vim.fn.expand("%:p:h") },
    function(result)
      if not current() then
        return
      end
      local ok, doc = pcall(vim.json.decode, result.stdout or "")
      if not ok or result.code ~= 0 then
        notify(
          vim.trim(result.stderr or "") ~= "" and vim.trim(result.stderr)
            or "Python documentation lookup failed",
          vim.log.levels.ERROR
        )
      elseif doc.error then
        notify(doc.error)
      else
        local _, window = vim.lsp.util.open_floating_preview(
          doc.lines,
          "text",
          { border = "rounded", focus_id = "phonon-python-doc", title = " Python documentation " }
        )
        previews[buffer] = { window = window, current = current }
      end
    end
  )
end
function M.manual(section)
  local ft = vim.bo.filetype
  if ft == "python" then
    return M.python()
  end
  local topic = vim.fn.expand("<cword>")
  if topic == "" then
    notify("No symbol under the cursor")
    return
  end
  if vim.fn.executable("man") ~= 1 then
    notify("The 'man' program is not installed", vim.log.levels.ERROR)
    return
  end
  local sections = section and { tostring(section) }
    or (ft == "kickass" and { "99" } or ((ft == "c" or ft == "cpp") and { "2", "3" } or { "1" }))
  if ft == "kickass" then
    topic = topic:lower()
  end
  local buffer, current = origin()
  local function lookup(index)
    if not current() then
      return
    end
    if not sections[index] then
      notify("No manual entry for '" .. topic .. "' in sections " .. table.concat(sections, ", "))
      return
    end
    run(buffer, { "man", "-w", sections[index], topic }, nil, function(result)
      if not current() then
        return
      end
      if result.code == 0 and vim.trim(result.stdout or "") ~= "" then
        vim.cmd.Man({ args = { sections[index], topic } })
      else
        lookup(index + 1)
      end
    end)
  end
  lookup(1)
end
function M.symbol()
  if vim.v.count > 0 then
    return M.manual(vim.v.count)
  end
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
    if client:supports_method("textDocument/hover", 0) then
      vim.lsp.buf.hover({ border = "rounded" })
      return
    end
  end
  local ft = vim.bo.filetype
  if ft == "python" then
    return M.python()
  end
  if ft == "c" or ft == "cpp" or ft == "kickass" then
    return M.manual()
  end
  if ft == "lua" then
    local word = vim.fn.expand("<cword>")
    if word:match("^nvim_") and pcall(vim.cmd.help, { args = { word .. "()" } }) then
      return
    end
    notify("No local help for this Lua symbol; attach lua_ls for symbol documentation")
    return
  end
  -- Respect filetype-specific keywordprg (e.g. Vim help or shell builtins).
  if
    ft == "help"
    or ft == "man"
    or ft == "vim"
    or ft == "sh"
    or ft == "bash"
    or ft == "zsh"
    or (vim.bo.keywordprg ~= "" and vim.bo.keywordprg ~= vim.go.keywordprg)
  then
    local ok, err = pcall(vim.cmd.normal, { args = { "K" }, bang = true })
    if not ok then
      notify(tostring(err), vim.log.levels.ERROR)
    end
    return
  end
  notify("No symbol documentation provider in this buffer; F1 opens the configuration guide")
end
vim.api.nvim_create_autocmd("BufWipeout", {
  group = vim.api.nvim_create_augroup("PhononDocumentation", { clear = true }),
  callback = function(event)
    if pending[event.buf] then
      pending[event.buf]:kill(15)
      pending[event.buf] = nil
    end
    previews[event.buf] = nil
  end,
})
return M
