-- File: lua/rootmeta.lua
-- Project metadata handling for Neovim (.nvim folder based)
-- Provides root detection, creation, deletion, moving and JSON metadata loading.

local RootMeta = {}

-- Holds the currently detected project root (string or nil).
RootMeta.root = nil

-- Holds metadata tables, keyed by filename (Strategy B).
-- Example: RootMeta.meta["docpair.json"] = { ... }
RootMeta.meta = {}

-- Holds alias tables (filename without extension).
-- Example: RootMeta.aliases["docpair"] = RootMeta.meta["docpair.json"]
RootMeta.aliases = {}

---------------------------------------------------------------------
-- Walks upward from the given path to find a `.nvim` folder.
--
-- @param path (string|nil) Start path. Defaults to current buffer path.
-- @return (string|nil) The project root directory (parent of .nvim) or nil.
---------------------------------------------------------------------
local function select_root(root)
  if RootMeta.root ~= root then
    RootMeta.meta, RootMeta.aliases = {}, {}
  end
  RootMeta.root = root
end

function RootMeta.find_root(path)
  local start_path = path or vim.fn.expand("%:p:h")
  local dir = vim.fs.normalize(vim.fn.fnamemodify(start_path, ":p"))
  while dir do
    if vim.fn.isdirectory(dir .. "/.nvim") == 1 then
      select_root(dir)
      return dir
    end
    local parent = vim.fs.dirname(dir)
    if parent == dir then
      break
    end
    dir = parent
  end
  select_root(nil)
  return nil
end

---------------------------------------------------------------------
-- Creates a `.nvim` folder in the given path (or cwd if none).
-- Fails if a `.nvim` already exists in any parent directory.
--
-- @param path (string|nil) The base directory. Defaults to current working directory.
-- @return (string|nil) Path to created .nvim folder, or nil if not created.
---------------------------------------------------------------------
function RootMeta.make_root(path)
  local base = vim.fs.normalize(vim.fn.fnamemodify(path or vim.fn.getcwd(), ":p"))

  -- Check if any parent already has .nvim
  if RootMeta.find_root(base) then
    vim.notify("Cannot create new project root: .nvim already exists above " .. base, vim.log.levels.WARN)
    return nil
  end

  local target = base .. "/.nvim"
  if vim.fn.isdirectory(target) == 0 then
    vim.fn.mkdir(target, "p")
    select_root(base)
    vim.notify("Created project root at " .. target, vim.log.levels.INFO)
    return target
  else
    vim.notify(".nvim already exists at " .. target, vim.log.levels.WARN)
    return nil
  end
end

---------------------------------------------------------------------
-- Deletes the `.nvim` folder of the current or given root.
--
-- @param root (string|nil) Project root. Defaults to RootMeta.root.
-- @return (boolean) true if deleted, false otherwise.
---------------------------------------------------------------------
function RootMeta.delete_root(root)
  local base = root or RootMeta.root
  if not base then
    vim.notify("No project root known", vim.log.levels.WARN)
    return false
  end
  local target = base .. "/.nvim"
  if vim.fn.isdirectory(target) == 1 then
    vim.fn.delete(target, "rf")
    if RootMeta.root == base then
      RootMeta.root = nil
      RootMeta.meta = {}
      RootMeta.aliases = {}
    end
    vim.notify("Deleted project root at " .. target, vim.log.levels.INFO)
    return true
  else
    vim.notify("No .nvim folder found at " .. target, vim.log.levels.WARN)
    return false
  end
end

---------------------------------------------------------------------
-- Moves a `.nvim` folder from one project root to another path.
--
-- @param from (string|nil) Source root. Defaults to RootMeta.root.
-- @param to (string) Destination root (must not already contain .nvim).
-- @return (string|nil) New path of moved .nvim or nil on error.
---------------------------------------------------------------------
function RootMeta.move_root(from, to)
  local src_root = from or RootMeta.root
  if not src_root then
    vim.notify("No source root defined", vim.log.levels.WARN)
    return nil
  end
  local src = src_root .. "/.nvim"
  local dest = to .. "/.nvim"

  if vim.fn.isdirectory(src) == 0 then
    vim.notify("No .nvim folder found at " .. src, vim.log.levels.WARN)
    return nil
  end
  if vim.fn.isdirectory(dest) == 1 then
    vim.notify("Destination already has .nvim: " .. dest, vim.log.levels.ERROR)
    return nil
  end

  local ok, err = os.rename(src, dest)
  if not ok then
    vim.notify("Failed to move root: " .. (err or ""), vim.log.levels.ERROR)
    return nil
  end

  select_root(vim.fs.normalize(vim.fn.fnamemodify(to, ":p")))
  vim.notify("Moved project root to " .. dest, vim.log.levels.INFO)
  return dest
end

---------------------------------------------------------------------
-- Loads all JSON files inside .nvim folder.
--
-- @param root (string|nil) Project root. Defaults to RootMeta.root.
-- @return (table) RootMeta.meta table (keyed by filename).
---------------------------------------------------------------------
function RootMeta.load(root)
  local base = root or RootMeta.root
  if not base then
    vim.notify("No project root set", vim.log.levels.WARN)
    return {}
  end

  local folder = base .. "/.nvim"
  if vim.fn.isdirectory(folder) == 0 then
    vim.notify("No .nvim folder found at " .. folder, vim.log.levels.WARN)
    return {}
  end

  select_root(vim.fs.normalize(vim.fn.fnamemodify(base, ":p")))
  RootMeta.meta = {}
  RootMeta.aliases = {}

  local handle = vim.uv.fs_scandir(folder)
  if not handle then
    return {}
  end

  while true do
    local name, t = vim.uv.fs_scandir_next(handle)
    if not name then
      break
    end
    if t == "file" and name:match("%.json$") then
      local filepath = folder .. "/" .. name
      local ok, content = pcall(vim.fn.readfile, filepath)
      if ok and content then
        local joined = table.concat(content, "\n")
        local ok2, parsed = pcall(vim.fn.json_decode, joined)
        if ok2 and type(parsed) == "table" then
          RootMeta.meta[name] = parsed
          local alias = name:gsub("%.json$", "")
          RootMeta.aliases[alias] = parsed
        else
          vim.notify("Failed to parse JSON: " .. filepath, vim.log.levels.ERROR)
        end
      end
    end
  end

  return RootMeta.meta
end

---------------------------------------------------------------------
-- Retrieves a value from metadata.
--
-- @param file (string) Filename like "docpair.json" or alias like "docpair".
-- @param keypath (string|nil) Dotted key path like "a.b.c". If nil, returns full table.
-- @return (any|nil) Value at path or nil if not found.
---------------------------------------------------------------------
function RootMeta.get(file, keypath)
  local tbl = RootMeta.meta[file] or RootMeta.aliases[file]
  if not tbl then
    return nil
  end
  if not keypath then
    return tbl
  end

  local cur = tbl
  for k in string.gmatch(keypath, "[^%.]+") do
    if type(cur) ~= "table" then
      return nil
    end
    cur = cur[k]
  end
  return cur
end

---------------------------------------------------------------------
-- User Commands
---------------------------------------------------------------------

-- :MakeProjectRoot [path]
vim.api.nvim_create_user_command("MakeProjectRoot", function(opts)
  RootMeta.make_root(opts.fargs[1])
end, { nargs = "?", complete = "dir", desc = "Create .nvim project root" })

-- :FindProjectRoot [path]
vim.api.nvim_create_user_command("FindProjectRoot", function(opts)
  local target = opts.fargs[1]
  local found = RootMeta.find_root(target)
  if found then
    vim.notify("Project root found: " .. found, vim.log.levels.INFO)
  else
    vim.notify("No .nvim project root found", vim.log.levels.WARN)
  end
end, { nargs = "?", complete = "dir", desc = "Find .nvim project root" })

-- :DeleteProjectRoot [path]
vim.api.nvim_create_user_command("DeleteProjectRoot", function(opts)
  RootMeta.delete_root(opts.fargs[1])
end, { nargs = "?", complete = "dir", desc = "Delete .nvim project root" })

-- :MoveProjectRoot {to}
vim.api.nvim_create_user_command("MoveProjectRoot", function(opts)
  if #opts.fargs < 1 then
    vim.notify("Usage: :MoveProjectRoot {to}", vim.log.levels.ERROR)
    return
  end
  local to = opts.fargs[1]
  RootMeta.move_root(nil, to)
end, { nargs = 1, complete = "dir", desc = "Move .nvim project root" })

-- :ReloadProjectMeta (already defined earlier)

vim.api.nvim_create_user_command("ReloadProjectMeta", function()
  if RootMeta.root then
    RootMeta.load(RootMeta.root)
    vim.notify("RootMeta reloaded from " .. RootMeta.root, vim.log.levels.INFO)
  else
    vim.notify("No RootMeta.root set", vim.log.levels.WARN)
  end
end, {})

return RootMeta
