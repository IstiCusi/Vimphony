local M = {}
local uv = vim.uv

local function anyzig_resolve(version)
  local home = vim.env.HOME
  local appdata = home .. "/.local/share/anyzig"
  local hashstore = appdata .. "/hashstore"

  local fname = hashstore .. "/zig-" .. version
  local f = io.open(fname, "r")
  if not f then
    return nil, "Version " .. version .. " nicht im hashstore gefunden"
  end
  local hash = f:read("*l")
  f:close()

  local zig_cache = vim.env.ZIG_GLOBAL_CACHE_DIR or (home .. "/.cache/zig")
  local install_path = zig_cache .. "/p/" .. hash

  if uv.fs_stat(install_path) then
    return install_path
  else
    return nil, "Kein Installationsordner unter " .. install_path
  end
end

vim.api.nvim_create_user_command("OpenAnyZigDirectory", function(opts)
  local version = opts.args
  if version == "" then
    print("Usage: :OpenAnyZigDirectory <zig-version>")
    return
  end

  local dir, err = anyzig_resolve(version)
  if not dir then
    vim.api.nvim_echo({ { err, "ErrorMsg" } }, true, {})
    return
  end

  local esc = vim.fn.fnameescape(dir)

  if pcall(require, "oil") then
    vim.cmd("Oil " .. esc)
    return
  end

  if pcall(require, "nvim-tree") then
    require("nvim-tree.api").tree.open(dir)
    return
  end

  vim.cmd("edit " .. esc)
end, { nargs = 1 })

local function open_anyzig_file(version, relpath)
  local dir, err = anyzig_resolve(version)
  if not dir then
    vim.api.nvim_echo({ { err, "ErrorMsg" } }, true, {})
    return
  end

  local fullpath = dir .. relpath
  local esc = vim.fn.fnameescape(fullpath)

  if pcall(require, "oil") then
    vim.cmd("edit " .. esc) -- Oil kann keine einzelnen Files öffnen
    return
  end

  if pcall(require, "nvim-tree") then
    require("nvim-tree.api").tree.open(fullpath)
    return
  end

  vim.cmd("edit " .. esc)
end

function M.open()
  local link = vim.fn.expand("<cfile>")

  local version, relpath = link:match("^anyzig://([^/]+)(/.*)$")
  if version then
    open_anyzig_file(version, relpath)
    return
  end

  local urls = require("config.links").urls()

  for _, url in ipairs(urls) do
    local zig_version, zig_path = url:match("^anyzig://([^/]+)(/.*)$")
    if zig_version then
      open_anyzig_file(zig_version, zig_path)
      return
    end
    if url:match("^file://") then
      local uri, line, col = url:match("^(file://.-)#L(%d+)C(%d+)$")

      if not uri then
        uri, line = url:match("^(file://.-)#L(%d+)$")
      end

      if not uri then
        uri = url:gsub("#.*$", "")
      end

      local path = vim.uri_to_fname(uri)

      local current_win = vim.api.nvim_get_current_win()
      local config = vim.api.nvim_win_get_config(current_win)

      if config.relative ~= "" then
        local previous_win = vim.fn.win_getid(vim.fn.winnr("#"))

        if previous_win ~= 0 and vim.api.nvim_win_is_valid(previous_win) then
          vim.api.nvim_set_current_win(previous_win)
        end
      end

      vim.api.nvim_cmd({ cmd = "edit", args = { path } }, {})

      if line then
        vim.api.nvim_win_set_cursor(0, {
          tonumber(line),
          math.max((tonumber(col) or 1) - 1, 0),
        })
      end

      return
    end
  end

  for _, url in ipairs(urls) do
    local _, err = vim.ui.open(url)

    if err then
      vim.notify(err, vim.log.levels.ERROR)
    end
  end
end
return M
