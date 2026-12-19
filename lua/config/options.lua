---  -------------------------- Editor Options --------------------------------
local opt = vim.opt
---  ------------------------ Leader and Providers ----------------------------
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.loaded_perl_provider = 0
vim.g.netrw_liststyle = 3 -- retain the personal preference if netrw is used
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Preserve the selected pyenv interpreter without constructing paths from errors.
local python
if vim.fn.executable("pyenv") == 1 then
  local result = vim.system({ "pyenv", "which", "python" }, { text = true }):wait()
  if result.code == 0 then
    python = vim.trim(result.stdout or "")
  end
end
if not python or vim.fn.executable(python) ~= 1 then
  python = vim.fn.exepath("python3")
end
if python ~= "" then
  vim.g.python3_host_prog = python
end

---  ----------------------------- Clipboard ----------------------------------
if require("config.compat").is_termux() then
  if vim.fn.executable("termux-clipboard-set") == 1 and vim.fn.executable("termux-clipboard-get") == 1 then
    local copy = { "termux-clipboard-set" }
    local paste = { "termux-clipboard-get" }
    vim.g.clipboard = {
      name = "Android",
      copy = { ["+"] = copy, ["*"] = copy },
      paste = { ["+"] = paste, ["*"] = paste },
      cache_enabled = 0,
    }
    opt.clipboard:append("unnamedplus")
  else
    opt.clipboard:remove({ "unnamed", "unnamedplus" })
    vim.schedule(function()
      vim.notify("Android clipboard: install Termux:API and run pkg install termux-api, then restart Vimphony.",
        vim.log.levels.WARN)
    end)
  end
else
  vim.g.clipboard = "osc52"
  opt.clipboard:append("unnamedplus")
end
opt.backspace = "indent,eol,start"
---  ---------------------- Line Numbers and Display --------------------------
opt.relativenumber = true
opt.number = true
opt.wrap = false
opt.cursorline = true
opt.signcolumn = "yes"
---  ------------------------- Tabs and Indentation ---------------------------
opt.autoindent = true
opt.expandtab = true
opt.tabstop = 2
opt.shiftwidth = 2
---  --------------------------- Search and Keys ------------------------------
opt.ignorecase = true
opt.smartcase = true
opt.timeout = true
opt.timeoutlen = 1000 -- original Neovim timeout; Which-Key has its own display delay
---  -------------------------- Session Contents ------------------------------
-- Tool panels are live views. Saving blank/nofile windows would restore stale
-- debugger and inspector buffers, including their buffer-local mappings.
opt.sessionoptions = "buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions"
