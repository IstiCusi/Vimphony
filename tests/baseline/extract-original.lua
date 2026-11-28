-- Extraction only: do not execute actions or load third-party plugins.
local root, output = arg[1], arg[2]
local entries, events, context = {}, {}, "global"
local function record(mode, lhs, rhs, opts)
  for _, m in ipairs(type(mode) == "table" and mode or {mode}) do
    entries[#entries+1] = { mode=m, lhs=lhs, context=context,
      rhs=type(rhs)=="string" and rhs or "<callback>", description=(opts or {}).desc }
  end
end
vim.keymap.set = record
vim.api.nvim_set_keymap = record
vim.api.nvim_create_autocmd = function(event, opts)
  events[#events+1] = {event=event, opts=opts}
  return #events
end
dofile(root .. "/lua/keymaps.lua")
dofile(root .. "/lua/functions.lua")
Phonon.autoSession()
Phonon.harpoonKeys()
local function tablekeys(list)
  for _, k in ipairs(list) do record(k.mode or "n", k[1], k[2], k) end
end
tablekeys(Phonon.telescope)
tablekeys(Phonon.troubleKeys)
tablekeys(Phonon.lazyGitkeys)
tablekeys(Phonon.docpairKeys)
tablekeys(Phonon.venvKeys)
tablekeys({Phonon.maximizerKeys})
for _, file in ipairs({"clective", "nvim-dap", "vimwiki"}) do
  local spec = dofile(root .. "/lua/plugins/" .. file .. ".lua")
  context = file
  if spec.keys then tablekeys(spec.keys) end
  for _, item in ipairs(spec) do
    if type(item)=="table" and item.keys then tablekeys(item.keys) end
  end
end
context = "python"
for _, e in ipairs(events) do
  if e.event == "FileType" and e.opts.pattern == "python" then e.opts.callback({buf=0}) end
end
context = "lsp"
Phonon.lsp_on_attach(0)
context = "git"
package.loaded.gitsigns=setmetatable({}, {__index=function() return function() end end})
Phonon.gitKeys(0)
context = "substitute"
for _, k in ipairs(Phonon.substitute_keymaps) do record(k[1],k[2],k[3],{desc=k[4]}) end
context = "kickass"
for action, lhs in pairs(Phonon.kicknvim_keys) do record("n",lhs,action,{}) end
local result={ commit="0e9d664", entries=entries, groups=Phonon.keygroups,
  selection=Phonon.treesitterSelection, surround=Phonon.surroundKeys, vm=Phonon.VM_maps }
vim.fn.writefile({vim.json.encode(result)},output)
vim.cmd.qa({bang=true})
