return {
  "mfussenegger/nvim-lint",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    local lint = require("lint")
    -- Keep the upstream parser. Clective supplies the same compile flags used by
    -- clangd, including the selected Amiga/C64 SDK instead of host-only headers.
    local default = vim.deepcopy(lint.linters.clangtidy)
    lint.linters.clangtidy = function()
      local linter = vim.deepcopy(default)
      local clective = package.loaded.clective
      local context = clective and clective.context(0)
      if context then
        linter.append_fname = false
        linter.args = { "--quiet", vim.api.nvim_buf_get_name(0), "--" }
        for i = 2, #context.command - 1 do
          linter.args[#linter.args + 1] = context.command[i]
        end
      end
      return linter
    end
    lint.linters_by_ft = {
      javascript = { "eslint_d" },
      typescript = { "eslint_d" },
      javascriptreact = { "eslint_d" },
      typescriptreact = { "eslint_d" },
      svelte = { "eslint_d" },
      python = { "pylint" },
      cpp = { "clangtidy" },
      c = { "clangtidy" },
      lua = { "luacheck" },
      java = { "checkstyle" },
    }
    local group = vim.api.nvim_create_augroup("PhononLint", { clear = true })
    vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
      group = group,
      callback = function(event)
        if vim.bo[event.buf].buftype ~= "" or vim.api.nvim_buf_get_name(event.buf) == "" then
          return
        end
        vim.api.nvim_buf_call(event.buf, function()
          local clective = package.loaded.clective
          local context = clective and clective.context(0)
          lint.try_lint(nil, context and { cwd = context.directory } or nil)
        end)
      end,
    })
  end,
}
