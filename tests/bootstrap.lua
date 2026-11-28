-- Test harness only. No production warnings are disabled by this file.
_G.test_messages = {}
_G.test_overrides = {}
vim.notify = function(message, level)
  test_messages[#test_messages + 1] = { message = tostring(message), level = level or 2 }
end
local original_require, decorated = require, {}
_G.require = function(name)
  if name == "image" then
    if not decorated[name] then
      decorated[name] = true
      test_overrides[#test_overrides + 1] = "Kitty image rendering requires a real supported terminal"
    end
    return { setup = function() end }
  end
  local module = original_require(name)
  if name == "config.options" and not decorated[name] then
    decorated[name] = true
    local registers = {}
    local function copy(reg)
      return function(lines, kind)
        registers[reg] = { lines, kind }
      end
    end
    local function paste(reg)
      return function()
        return registers[reg] or { {}, "v" }
      end
    end
    vim.g.clipboard = {
      name = "test memory clipboard",
      copy = { ["+"] = copy("+"), ["*"] = copy("*") },
      paste = { ["+"] = paste("+"), ["*"] = paste("*") },
      cache_enabled = 0,
    }
    test_overrides[#test_overrides + 1] = "Memory clipboard instead of terminal OSC52"
  end
  if type(module) == "table" and not decorated[name] then
    decorated[name] = true
    if name == "lazy" then
      local setup = module.setup
      module.setup = function(opts)
        opts.install = { missing = false }
        opts.checker = { enabled = false }
        opts.change_detection = { enabled = false }
        opts.rocks = { enabled = false }
        opts.pkg = { enabled = false }
        opts.readme = { enabled = false }
        return setup(opts)
      end
    elseif
      name == "nvim-treesitter.configs"
      or name == "mason-lspconfig"
      or name == "mason-tool-installer"
    then
      local setup = module.setup
      module.setup = function(opts)
        opts = vim.deepcopy(opts or {})
        if name == "mason-tool-installer" then
          opts.run_on_start = false
        else
          opts.ensure_installed = {}
        end
        test_overrides[#test_overrides + 1] = "Disable downloads: " .. name
        return setup(opts)
      end
    elseif name == "config.lsp" then
      local setup = module.setup
      module.setup = function()
        setup()
        -- Real clangd is exercised. Other machines' SDK servers are replaced by
        -- an explicit protocol fixture in the capability/attach tests.
        for name in pairs(vim.lsp._enabled_configs) do
          if name ~= "clangd" then
            vim.lsp.enable(name, false)
          end
        end
        test_overrides[#test_overrides + 1] = "Only real clangd; other LSP toolchains use a protocol fixture"
      end
    elseif name == "lint" then
      local run = module.try_lint
      module.try_lint = function(names, opts)
        local selected = names or module.linters_by_ft[vim.bo.filetype] or {}
        if type(selected) == "string" then
          selected = { selected }
        end
        local available = {}
        for _, name in ipairs(selected) do
          local linter = module.linters[name]
          if type(linter) == "function" then
            linter = linter()
          end
          local cmd = type(linter.cmd) == "function" and linter.cmd() or linter.cmd
          if vim.fn.executable(cmd) == 1 then
            available[#available + 1] = name
          else
            test_overrides[#test_overrides + 1] = "Unavailable test-host executable: " .. cmd
          end
        end
        if #available > 0 then
          return run(available, opts)
        end
      end
    elseif name == "auto-session" then
      local setup = module.setup
      module.setup = function(opts)
        opts.root_dir = vim.fn.stdpath("state") .. "/sessions/"
        return setup(opts)
      end
    elseif name == "kicknvim" then
      module.install_manpages = function()
        test_overrides[#test_overrides + 1] = "Do not install host manual pages"
      end
      module.uninstall_manpages = function()
        error("Unexpected manual-page uninstall")
      end
    end
  end
  return module
end

_G.test_deprecations = {}
local deprecate = vim.deprecate
vim.deprecate = function(name, alternative, version, plugin, backtrace)
  test_deprecations[#test_deprecations + 1] =
    { name = name, alternative = alternative, version = version, plugin = plugin }
  return deprecate(name, alternative, version, plugin, backtrace)
end
