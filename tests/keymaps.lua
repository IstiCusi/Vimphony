vim.opt.rtp:prepend(vim.fn.getcwd())
vim.g.mapleader = " "
local k = require("keymaps")
assert(#k.audit() == 0)
local before = #k.python
k.python[#k.python + 1] = { "<leader>ff", "x", desc = "Accidental duplicate" }
assert(vim.tbl_contains(k.audit(), function(i)
  return i.kind == "duplicate" and i.context == "python"
end, { predicate = true }))
k.python[#k.python] = nil
k.python[#k.python + 1] = { "<leader>f", "x", desc = "Accidental prefix" }
assert(vim.tbl_contains(k.audit(), function(i)
  return i.kind == "prefix" and i.context == "python"
end, { predicate = true }))
k.python[#k.python] = nil
assert(#k.python == before and #k.audit() == 0)
print("PASS clean key definitions and detection of introduced duplicate/prefix conflicts")

-- Exercise the platform switch without a real Android clipboard.
local has, executable = vim.fn.has, vim.fn.executable
local original_prefix = vim.env.PREFIX
local native, pkg = false, false
local missing_client
local prefix = "/data/data/com.termux/files/usr"
vim.fn.has = function(name)
  if name == "termux" then return native and 1 or 0 end
  return has(name)
end
vim.fn.executable = function(name)
  if name == prefix .. "/bin/pkg" then return pkg and 1 or 0 end
  if name == "termux-clipboard-set" or name == "termux-clipboard-get" then
    return name == missing_client and 0 or 1
  end
  return executable(name)
end

local is_termux = require("config.compat").is_termux
vim.env.PREFIX = "/usr"
assert(not is_termux())
vim.env.PREFIX = prefix
assert(not is_termux(), "a forwarded PREFIX must not activate tablet settings")
dofile("lua/config/options.lua")
k.setup()
assert(vim.g.clipboard == "osc52" and vim.tbl_contains(vim.opt.clipboard:get(), "unnamedplus"))
assert(vim.fn.maparg("`", "i") == "" and vim.fn.maparg("`", "c") == "")

pkg = true
assert(is_termux(), "Neovim 0.11 fallback")
vim.env.PREFIX, pkg, native = nil, false, true
assert(is_termux(), "native Termux feature")
dofile("lua/config/options.lua")
local provider = vim.g.clipboard
assert(provider.name == "Android" and provider.cache_enabled == 0)
for _, reg in ipairs({ "+", "*" }) do
  assert(vim.deep_equal(provider.copy[reg], { "termux-clipboard-set" }))
  assert(vim.deep_equal(provider.paste[reg], { "termux-clipboard-get" }))
end
k.setup()
vim.keymap.set("i", "`", "plugin default", { buffer = 0 })
vim.api.nvim_exec_autocmds("InsertEnter", {})
assert(vim.wait(500, function()
  local m = vim.fn.maparg("`", "i", false, true)
  return m.buffer == 1 and m.nowait == 1 and m.rhs == "<Esc>"
end))
assert(vim.fn.maparg("`", "n") == "" and vim.fn.maparg("~", "i") == "")
local keys = vim.api.nvim_replace_termcodes(":let g:termux_command_ran = 1`", true, false, true)
vim.api.nvim_feedkeys(keys, "xt", false)
assert(vim.g.termux_command_ran == nil and vim.fn.mode() == "n", "backtick must discard the Ex command")
vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(":let g:termux_literal = '<C-v>`'<CR>", true, false, true), "xt", false)
assert(vim.g.termux_literal == "`", "Ctrl-V quotes a backtick on the command line")

for _, name in ipairs({ "termux-clipboard-get", "termux-clipboard-set" }) do
  missing_client = name
  vim.opt.clipboard:append("unnamedplus")
  dofile("lua/config/options.lua")
  assert(not vim.tbl_contains(vim.opt.clipboard:get(), "unnamedplus"))
end
vim.fn.has, vim.fn.executable, vim.env.PREFIX = has, executable, original_prefix
print("PASS desktop, Termux clipboard, missing clients and buffer-local Insert-mode Escape")
