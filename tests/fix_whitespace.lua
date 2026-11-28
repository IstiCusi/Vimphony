-- Run from the configuration root: nvim --headless -u NONE -l tests/fix_whitespace.lua
vim.opt.rtp:prepend(vim.fn.getcwd())
require("config.commands").setup()
local api = vim.api
local passed = 0
local function check(condition, message)
  assert(condition, message)
  passed = passed + 1
end
local function same(actual, expected, message)
  check(vim.deep_equal(actual, expected), message .. ": " .. vim.inspect(actual))
end
local function fixture(lines)
  local buf = api.nvim_create_buf(true, false)
  api.nvim_set_current_buf(buf)
  vim.bo[buf].undolevels = -1
  api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].undolevels = 1000
  vim.bo[buf].modified = false
  return buf
end

local original = {
  "# Images  ", "", "Grüße 🐧\t ", "![first](vimphony.png)   ",
  "keep  inner  spaces", "\t", "text\t\t", "", "line 9", "line 10",
  "![second](vimphony.png)\t", "line 12", "line 13", "line 14", "line 15",
  "line 16", "line 17", "![last](vimphony.png)  ",
}
local cleaned = vim.tbl_map(function(line) return (line:gsub("%s+$", "")) end, original)
local buf = fixture(original)
local win = api.nvim_get_current_win()
local ns = api.nvim_create_namespace("fix-whitespace-image-regression")
local anchors = {}
for _, row in ipairs({ 0, 3, 5, 10, 17 }) do
  anchors[#anchors + 1] = {
    id = api.nvim_buf_set_extmark(buf, ns, row, 0, { virt_lines = { { { " ", "" } } } }),
    row = row,
  }
end
local errors, events = {}, 0
local group = api.nvim_create_augroup("FixWhiteSpaceRegression", { clear = true })
api.nvim_create_autocmd("TextChanged", {
  group = group,
  buffer = buf,
  callback = function()
    events = events + 1
    for _, anchor in ipairs(anchors) do
      local pos = api.nvim_buf_get_extmark_by_id(buf, ns, anchor.id, {})
      -- The same native screenpos call used by image.nvim's renderer. Do not
      -- clamp the row: the test must catch a mark pushed beyond the buffer.
      local ok, err = pcall(vim.fn.screenpos, win, pos[1] + 1, pos[2] + 1)
      if not ok then errors[#errors + 1] = tostring(err) end
    end
  end,
})
api.nvim_win_set_cursor(win, { 5, 4 })
local view = vim.fn.winsaveview()
vim.fn.setreg("a", "untouched register")
vim.fn.setreg("/", "untouched search")
local registers = { vim.fn.getreg("a"), vim.fn.getreg("/"), vim.fn.getreg('"') }
vim.cmd.FixWhiteSpace()
api.nvim_exec_autocmds("TextChanged", { buffer = buf })
check(events > 0, "TextChanged remains enabled")
check(#errors == 0, "image position became invalid: " .. table.concat(errors, "; "))
same(api.nvim_buf_get_lines(buf, 0, -1, false), cleaned, "only trailing whitespace removed")
check(api.nvim_buf_line_count(buf) == #original, "line count preserved")
same(vim.fn.winsaveview(), view, "cursor and view preserved")
same({ vim.fn.getreg("a"), vim.fn.getreg("/"), vim.fn.getreg('"') }, registers, "registers and search preserved")
for _, anchor in ipairs(anchors) do
  same(api.nvim_buf_get_extmark_by_id(buf, ns, anchor.id, {}), { anchor.row, 0 }, "image anchor preserved")
end
vim.cmd.undo()
same(api.nvim_buf_get_lines(buf, 0, -1, false), original, "one undo restores every changed line")
vim.cmd.redo()
same(api.nvim_buf_get_lines(buf, 0, -1, false), cleaned, "one redo restores the cleanup")

local tick = api.nvim_buf_get_changedtick(buf)
local sequence = vim.fn.undotree().seq_cur
vim.cmd.FixWhiteSpace()
check(api.nvim_buf_get_changedtick(buf) == tick, "second cleanup does not change the buffer")
check(vim.fn.undotree().seq_cur == sequence, "second cleanup does not add undo history")

buf = fixture({ "already clean", "" })
tick = api.nvim_buf_get_changedtick(buf)
vim.cmd.FixWhiteSpace()
check(not vim.bo[buf].modified, "clean buffer remains unmodified")
check(api.nvim_buf_get_changedtick(buf) == tick, "clean buffer produces no change event")

buf = fixture({ "one  ", "two\t", "" })
vim.bo[buf].undolevels = -1
vim.cmd.FixWhiteSpace()
same(api.nvim_buf_get_lines(buf, 0, -1, false), { "one", "two", "" }, "cleanup works with undo disabled")

buf = fixture({ "\t \t", "", "tail\t" })
api.nvim_win_set_cursor(0, { 3, 4 })
vim.cmd.FixWhiteSpace()
same(api.nvim_buf_get_lines(buf, 0, -1, false), { "", "", "tail" }, "whitespace-only lines remain as empty lines")
check(api.nvim_win_get_cursor(0)[1] == 3, "cursor stays on its line when its trailing space is deleted")

buf = fixture({ "protected  " })
vim.bo[buf].modifiable = false
local ok = pcall(vim.cmd.FixWhiteSpace)
check(not ok, "unmodifiable buffer reports an error")
same(api.nvim_buf_get_lines(buf, 0, -1, false), { "protected  " }, "unmodifiable buffer remains intact")
api.nvim_del_augroup_by_id(group)
print("PASS " .. passed .. " FixWhiteSpace checks (native extmarks, TextChanged, undo/redo, view, registers and no-op)")
