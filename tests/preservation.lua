-- Compare against extracted ORIGINAL definitions, not a list generated from
-- the cleanup. Run: nvim --headless -u NONE -l tests/preservation.lua
local root = vim.fn.getcwd()
vim.opt.rtp:prepend(root)
vim.g.mapleader = " "
local old = vim.json.decode(table.concat(vim.fn.readfile(root .. "/tests/baseline/original-bindings.json"), "\n"))
local keys = require("keymaps")
local current, context = {}, "global"
local function normalize(lhs)
  return (lhs:gsub("<[^>]+>", string.lower))
end
local function modes(mode)
  local result = {}
  for _, m in ipairs(type(mode)=="table" and mode or {mode or "n"}) do
    if m == "v" then vim.list_extend(result, {"x","s"}) else result[#result+1]=m end
  end
  return result
end
local function collect(entries)
  for _, entry in ipairs(entries) do
    for _, mode in ipairs(modes(entry.mode)) do
      local id=mode .. ":" .. normalize(entry[1])
      current[id]=current[id] or {}
      current[id][#current[id]+1]={context=context, rhs=entry[2], desc=entry.desc}
    end
  end
end
for _, section in ipairs({"global","navigation","diagnostics","telescope","docpair","surround",
  "trouble","maximizer","lazygit","wiki_index","todo","substitute","debug","clective",
  "python","neorg","wiki","kickass_keys"}) do
  context=section; collect(keys[section])
end
keys.apply=collect
context="lsp"
local get_clients = vim.lsp.get_clients
vim.lsp.get_clients=function() return {{id=1,supports_method=function()return true end}} end
keys.lsp(0)
vim.lsp.get_clients = get_clients
context="git"
package.loaded.gitsigns=setmetatable({}, {__index=function()return function()end end})
keys.git(0)
-- A duplicate in the original means the last assignment was effective.
local effective={}
for _, entry in ipairs(old.entries) do
  for _, mode in ipairs(modes(entry.mode)) do
    effective[entry.context .. ":" .. mode .. ":" .. normalize(entry.lhs)]={entry=entry,mode=mode}
  end
end
local rows, missing = {}, {}
for _, item in pairs(effective) do
  local e=item.entry
  local found=current[item.mode .. ":" .. normalize(e.lhs)]
  if not found then missing[#missing+1]=e.context .. ":" .. item.mode .. ":" .. e.lhs end
  local destinations={}
  for _, candidate in ipairs(found or {}) do destinations[#destinations+1]=candidate.context end
  rows[#rows+1]={key=e.lhs,mode=item.mode,original_context=e.context,new_contexts=destinations,
    original_action=e.rhs,original_description=e.description,present=found~=nil}
  -- Plug mappings encode an action, so verify it as well as key presence.
  if e.rhs:match("^<Plug>") and found then
    assert(vim.tbl_contains(found,function(c)return c.rhs==e.rhs end,{predicate=true}),"Changed Plug action: " .. e.lhs)
  end
end
assert(#missing==0,"LOST ORIGINAL MAPPINGS: " .. table.concat(missing,", "))
assert(keys.wiki_prefix=="<leader>w", "Original wiki prefix changed")
assert(current["n:<leader>GG"][1].rhs=='gg"_dG', "GG must preserve the clipboard")
assert(current["n:<leader>Kw"][1].rhs=="<cmd>Telescope lsp_dynamic_workspace_symbols<CR>")
assert(current["n:<leader>Ko"][1].rhs=="<cmd>Telescope lsp_document_symbols<CR>")
assert(current["n:<leader>k"][1].rhs==vim.lsp.buf.hover)
table.sort(rows,function(a,b)return a.key .. a.mode .. a.original_context < b.key .. b.mode .. b.original_context end)
vim.fn.mkdir(root .. "/tests/results","p")
vim.fn.writefile({vim.json.encode({passed=true,original_commit=old.commit,checked=#rows,rows=rows,
  scope="Personal mappings extracted from original keymaps, functions, Clective, DAP, Vimwiki and callback tables. Plugin-native defaults require integration tests."})},root .. "/tests/results/preservation.json")
print("PASS " .. #rows .. " original key/mode/context entries present; Plug actions and critical aliases preserved")
