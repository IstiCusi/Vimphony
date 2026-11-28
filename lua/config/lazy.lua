local root = vim.fn.stdpath("config") .. "/installations/plugins"
local lazypath = root .. "/lazy.nvim"
local lockfile = vim.fn.stdpath("config") .. "/lazy-lock.json"
if not vim.uv.fs_stat(lazypath) then
  local output = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    error("Could not install lazy.nvim:\n" .. output)
  end
  -- The moving stable tag may differ from the tested lockfile revision.
  if vim.fn.filereadable(lockfile) == 1 then
    local lock = vim.json.decode(table.concat(vim.fn.readfile(lockfile), "\n"))
    local revision = lock["lazy.nvim"] and lock["lazy.nvim"].commit
    if revision then
      for _, command in ipairs({
        { "git", "-C", lazypath, "fetch", "--depth=1", "origin", revision },
        { "git", "-C", lazypath, "checkout", "--detach", revision },
      }) do
        output = vim.fn.system(command)
        if vim.v.shell_error ~= 0 then
          error("Could not restore the locked lazy.nvim revision:\n" .. output)
        end
      end
    end
  end
end
vim.opt.rtp:prepend(lazypath)
require("lazy").setup({
  spec = { { import = "plugins" } },
  root = root,
  lockfile = lockfile,
  checker = { enabled = true, notify = false },
  change_detection = { notify = false },
})
