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
