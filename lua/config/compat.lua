-- Keep version-sensitive integration details here, not in every plugin spec.
local M = {}

M.minimum_version = "0.11.4"

function M.supported()
  return vim.fn.has("nvim-" .. M.minimum_version) == 1
end

function M.is_termux()
  if vim.fn.has("termux") == 1 then
    return true
  end
  -- Neovim 0.11 has no Termux feature flag. Check the local Termux install
  -- as well as PREFIX, which can also be forwarded to a remote shell.
  local prefix = "/data/data/com.termux/files/usr"
  return vim.env.PREFIX == prefix and vim.fn.executable(prefix .. "/bin/pkg") == 1
end

function M.check_version()
  if not M.supported() then
    error(string.format(
      "This configuration requires Neovim %s or newer; running %s (%s)",
      M.minimum_version,
      tostring(vim.version()),
      vim.v.progpath
    ), 0)
  end
end

function M.treesitter_generation()
  -- The retained master installer adds --no-bindings by default. That option
  -- is deprecated in CLI 0.25 and removed in 0.26. Use the installer's argument
  -- setting; do not patch the installed plugin or replace Neovim process APIs.
  -- Explicit ABI selection keeps generated parsers loadable by this editor.
  require("nvim-treesitter.install").ts_generate_args = {
    "generate",
    "--abi",
    tostring(vim.treesitter.language_version),
  }
end

function M.cmp_documentation()
  if vim.fn.has("nvim-0.12") == 0 then
    return
  end
  -- The locked nvim-cmp still renders through stylize_markdown, deprecated in
  -- 0.12. Render changed entries with Markdown syntax before its layout runs.
  -- Keep this adapter local to cmp; never replace an API on vim.lsp or filter
  -- deprecation messages. Remove it once upstream's renderer is migrated.
  local docs = require("cmp.view.docs_view")
  local open = docs.open
  docs.open = function(self, entry, view, bottom_up)
    if entry and view and require("cmp.config").get().window.documentation then
      if not self.entry or self.entry.id ~= entry.id then
        local lines = entry:get_documentation()
        if #lines == 0 then
          return self:close()
        end
        local buffer = self.window:get_buffer()
        vim.api.nvim_buf_set_lines(buffer, 0, -1, false, lines)
        vim.bo[buffer].syntax = "markdown"
        self.entry = entry
      end
    end
    return open(self, entry, view, bottom_up)
  end
end

function M.refresh_which_key(buffer)
  -- The locked Which-Key version caches its trigger after buffer-local LSP maps
  -- change. There is no public refresh API in that version. Keep this narrow
  -- workaround until the upstream trigger behavior passes our regression test.
  vim.schedule(function()
    if not vim.api.nvim_buf_is_valid(buffer) or not vim.api.nvim_buf_is_loaded(buffer) then
      return
    end
    local buffers = package.loaded["which-key.buf"]
    if buffers and type(buffers.get) == "function" then
      buffers.get({ buf = buffer, mode = "n", update = true })
    end
  end)
end

function M.format(options)
  options = vim.tbl_extend("force", {
    lsp_format = "fallback",
    async = false,
    timeout_ms = 1000,
  }, options or {})
  require("conform").format(options)
end

return M
