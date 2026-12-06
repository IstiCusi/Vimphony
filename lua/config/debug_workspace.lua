-- Remember native split sizes without recreating windows or touching buffers.
local M = {}

local function first_window(tree)
  return tree[1] == 'leaf' and tree[2] or first_window(tree[2][1])
end

function M.capture(tab)
  local tree = vim.fn.winlayout(vim.api.nvim_tabpage_get_number(tab))
  if #tree == 0 then return end
  local sizes, keys = {}, {}
  local function visit(node)
    if node[1] == 'leaf' then
      local window = node[2]
      sizes[window] = { width = vim.api.nvim_win_get_width(window), height = vim.api.nvim_win_get_height(window) }
      local key = vim.w[window].vimphony_workspace_key
      if type(key) == 'string' then keys[window] = key end
    else for _, child in ipairs(node[2]) do visit(child) end end
  end
  visit(tree)
  return { tree = tree, sizes = sizes, keys = keys }
end

---Restore sizes only when the original split tree still exists. New panes stay.
function M.restore(snapshot, tab, replacements)
  if not snapshot or not vim.api.nvim_tabpage_is_valid(tab) then return false end
  local targets = vim.tbl_extend('force', {}, replacements or {})
  -- An inspector can recreate its own detail pane in a compact layout. Only
  -- explicit stable pane identities may replace a vanished window ID.
  for old, key in pairs(snapshot.keys or {}) do
    if not vim.api.nvim_win_is_valid(old) and not targets[old] then
      local found, matches = nil, 0
      for _, window in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
        if vim.api.nvim_win_get_config(window).relative == '' and vim.w[window].vimphony_workspace_key == key then
          found, matches = window, matches + 1
        end
      end
      if matches == 1 then targets[old] = found end
    end
  end
  local tree = vim.deepcopy(snapshot.tree)
  local function replace(node)
    if node[1] == 'leaf' then node[2] = targets[node[2]] or node[2]
    else for _, child in ipairs(node[2]) do replace(child) end end
  end
  replace(tree)
  if not vim.deep_equal(tree, vim.fn.winlayout(vim.api.nvim_tabpage_get_number(tab))) then return false end
  -- Use window IDs; floating inspector bars can change native window numbers.
  -- Two passes, as in winrestcmd(), resolve nested row/column constraints.
  vim.api.nvim_win_call(first_window(tree), function()
    for _ = 1, 2 do
      local function resize(node)
        if node[1] == 'leaf' then
          local window = targets[node[2]] or node[2]
          local size = snapshot.sizes[node[2]]
          vim.api.nvim_win_set_height(window, size.height)
          vim.api.nvim_win_set_width(window, size.width)
        else for _, child in ipairs(node[2]) do resize(child) end end
      end
      resize(snapshot.tree)
    end
  end)
  return true
end

return M
