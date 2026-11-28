local M = {}
function M.check()
  local health = vim.health
  health.start("Personal Neovim configuration")
  local compat = require("config.compat")
  if compat.supported() then
    health.ok("Neovim " .. tostring(vim.version()) .. "; minimum: " .. compat.minimum_version)
  else
    health.error("Neovim " .. compat.minimum_version .. " or newer is required; executable: " .. vim.v.progpath)
  end
  local choices = {
    { "git" },
    { "rg" },
    { "fd", "fdfind" },
    { "cc", "gcc", "clang" },
    { "clangd" },
    { "clang-tidy" },
    { "python3" },
    { "node" },
    { "dotnet" },
    { "zoxide" },
    { "lazygit" },
    { "magick", "convert" },
    { "man" },
    { "pdflatex" },
    { "lpr" },
  }
  for _, alternatives in ipairs(choices) do
    local found
    for _, executable in ipairs(alternatives) do
      if vim.fn.executable(executable) == 1 then
        found = vim.fn.exepath(executable)
        break
      end
    end
    if found then
      health.ok(found)
    else
      health.warn(
        "Missing executable: " .. table.concat(alternatives, " / "),
        "Install it for the corresponding feature; tools supplied by Mason appear after Mason installation."
      )
    end
  end
  health.start("Personal toolchains (checked without changing them)")
  for _, path in ipairs({
    "~/.zvm/bin/zig",
    "~/.zvm/bin/zls",
    "~/.local/bin/pasls",
    "/usr/bin/fpc",
    "/usr/share/fpcsrc/3.2.2",
    "~/Development/codesnips/amiga/include",
    "~/Development/codesnips/amiga/AmigaDevCD/NDK/NDK_3.5/Include/include_h",
    "~/Development/lang/C64-oscar64/include",
    "~/Development/lang/C64-KickAssembler/KickAss.jar",
    "/home/phonon/Development/tools/OpenDebugAD7/extension/debugAdapters/bin/OpenDebugAD7",
    "/home/phonon/Development/tools/binutils-gdb/gdb/gdb",
  }) do
    local expanded = vim.fn.expand(path)
    if vim.uv.fs_stat(expanded) then
      health.ok(expanded)
    else
      health.warn("Personal toolchain path is absent: " .. expanded)
    end
  end
  health.start("Configuration ownership")
  local issues = require("keymaps").audit()
  for _, issue in ipairs(issues) do
    health.error(
      string.format(
        "%s key conflict in %s (%s): %s / %s",
        issue.kind,
        issue.context,
        issue.mode,
        issue.lhs,
        issue.other
      )
    )
  end
  if #issues == 0 then
    health.ok("No duplicate or ambiguous-prefix personal key definitions in global/filetype contexts")
  end
  health.info("All personal key choices: lua/keymaps.lua. Plugin defaults remain owned by the plugins.")
  health.info(
    "Diagnostics start OFF and Copilot starts OFF, matching the personal setup. Toggle with Space nd / Space cp."
  )
  local lock = vim.fn.stdpath("config") .. "/lazy-lock.json"
  health.info("Reproducible plugin versions: " .. lock .. ". Restore this lock before updating plugins.")
end
return M
