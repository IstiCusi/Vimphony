local M = {}
function M.find_in_tab()
  require("telescope.builtin").find_files({
    attach_mappings = function()
      local actions = require("telescope.actions")
      actions.select_default:replace(function(buf)
        actions.select_tab(buf)
      end)
      return true
    end,
  })
end
function M.oil_open()
  require("oil").open(vim.fn.getcwd())
end
function M.oil_split()
  vim.cmd.split()
  require("oil").open(vim.fn.getcwd())
end
function M.toggle_search()
  vim.o.hlsearch = not vim.o.hlsearch
end
function M.toggle_copilot()
  local command = require("copilot.command")
  local client = require("copilot.client")
  if not client.is_disabled() then
    command.disable()
  else
    command.enable()
  end
  vim.g.copilot_enabled = not client.is_disabled()
  if vim.g.copilot_enabled then
    require("copilot_cmp")
  end
  vim.cmd.redrawstatus()
end
function M.print_buffer()
  require("modules.print").print_buffer()
end
function M.harpoon_add()
  require("harpoon"):list():add()
end
function M.harpoon_menu()
  local h = require("harpoon")
  h.ui:toggle_quick_menu(h:list())
end
function M.python_docs()
  local word = vim.fn.expand("<cword>")
  if word == "" then
    return
  end
  local encoded = word:gsub("([^%w%-_%.~])", function(c)
    return string.format("%%%02X", c:byte())
  end)
  local url = "https://pyref.dev/is?symbol=" .. encoded
  for _, browser in ipairs({
    "google-chrome",
    "google-chrome-stable",
    "chromium",
    "chromium-browser",
    "xdg-open",
  }) do
    if vim.fn.executable(browser) == 1 then
      if vim.fn.jobstart({ browser, url }, { detach = true }) <= 0 then
        vim.notify("Could not launch browser", vim.log.levels.ERROR)
      end
      return
    end
  end
  vim.notify("No browser launcher found", vim.log.levels.ERROR)
end
function M.open_include()
  if require("clective.headers").directive(vim.api.nvim_get_current_line()) then
    require("clective").open()
  else
    vim.cmd.normal({ args = { "gf" }, bang = true })
  end
end
function M.open_or_create_file()
  if pcall(vim.cmd, "silent keepjumps normal! gf") then
    return
  end
  local path = vim.fn.expand("<cfile>")
  if path == "" then
    return
  end
  if not path:match("%.[%w_%-]+$") then
    path = path .. (vim.bo.suffixesadd:match("^[^,]+") or "")
  end
  path = vim.fn.expand(path)
  if not path:match("^/") then
    path = vim.fn.expand("%:p:h") .. "/" .. path
  end
  path = vim.fs.normalize(path)
  vim.fn.mkdir(vim.fs.dirname(path), "p")
  vim.api.nvim_cmd({ cmd = "edit", args = { path } }, {})
end
function M.capture_command()
  -- Execute exactly once. The former CmdlineLeavePre handler executed the same
  -- command again when Neovim subsequently accepted the command line.
  vim.ui.input({ prompt = "Copy output of command: " }, function(command)
    if not command or command == "" then
      return
    end
    local ok, output = pcall(function()
      if command:sub(1, 1) == "!" then
        return table.concat(vim.fn.systemlist(command:sub(2)), "\n")
      end
      return vim.api.nvim_exec2(command, { output = true }).output
    end)
    if not ok then
      vim.notify(output, vim.log.levels.ERROR)
      return
    end
    vim.fn.setreg("+", output)
    vim.notify("Command output copied to clipboard")
  end)
end
function M.restart_lsp()
  local clients = vim.lsp.get_clients({ bufnr = 0 })
  for _, client in ipairs(clients) do
    local buffers = vim.tbl_keys(client.attached_buffers)
    local config = client.config
    client:stop()
    local function restart(attempt)
      if not client:is_stopped() and attempt < 40 then
        vim.defer_fn(function()
          restart(attempt + 1)
        end, 50)
        return
      end
      for _, buffer in ipairs(buffers) do
        if vim.api.nvim_buf_is_valid(buffer) and vim.api.nvim_buf_is_loaded(buffer) then
          vim.lsp.start(config, { bufnr = buffer })
        end
      end
    end
    restart(0)
  end
end
return M
