-- Sprachserver und persönliche Toolchains
--
-- setup() ergänzt die Serverdefinitionen über vim.lsp.config und aktiviert sie über vim.lsp.enable.
-- cmp-nvim-lsp liefert gemeinsame Completion-Fähigkeiten. Lua LS, Pyright, clangd und weitere Server
-- behalten ihre Einstellungen. Pascal verwendet ~/.local/bin/pasls mit /usr/bin/fpc und den
-- FPC-Quellen 3.2.2. Zig und ZLS kommen aus ~/.zvm/bin. Diese Pfade werden nicht durch Mason ersetzt.
--
-- Clangd erkennt Projektmarker wie compile_commands.json, .clangd, CMakeLists.txt, Makefile oder .git.
-- ZLS sucht build.zig, build.zig.zon oder .git. MATLAB benutzt eigene .prj-/startup.m-Regeln und einen
-- Python-Modulaufruf. Die Svelte-Anbindung benachrichtigt den verbundenen Server beim Speichern von
-- JavaScript- und TypeScript-Dateien und entfernt ihre Ereignisse nach dem Stoppen. Mason aktiviert
-- keine parallelen Kopien dieser Server. Welche Tasten verfügbar sind, entscheidet keymaps nach den
-- tatsächlichen Fähigkeiten. Eine konfigurierte Definition beweist nicht, dass das externe Programm
-- auf dem Rechner installiert ist. [Mason](../plugins/mason.lua), [Tastenzentrale](../keymaps.lua).

local M = {}
function M.setup()
  local servers = {
    lua_ls = {},
    pasls = {
      cmd = { vim.fn.expand("~/.local/bin/pasls") },
      cmd_env = {
        PP = "/usr/bin/fpc",
        FPCDIR = "/usr/share/fpcsrc/3.2.2",
      },
      init_options = {
        checkSyntax = true,
        publishDiagnostics = true,
      },
    },

    zls = {
      cmd = {
        vim.fn.expand("~/.zvm/bin/zls"),
      },
      filetypes = { "zig" },
      root_markers = {
        "build.zig",
        "build.zig.zon",
        ".git",
      },
      settings = {
        zls = {
          zig_exe_path = vim.fn.expand("~/.zvm/bin/zig"),
        },
      },
    },

    clangd = {
      cmd = {
        "clangd",
        "--background-index",
      },
      root_markers = {
        "compile_commands.json",
        "compile_flags.txt",
        ".clangd",
        "CMakeLists.txt",
        "Makefile",
        ".git",
      },
    },
    pyright = {
      settings = {
        python = {
          analysis = { autoImportCompletions = true },
        },
      },
    },
    svelte = {
      on_attach = function(client)
        local group = vim.api.nvim_create_augroup("PhononSvelte" .. client.id, { clear = true })
        vim.api.nvim_create_autocmd("BufWritePost", {
          group = group,
          pattern = { "*.js", "*.ts" },
          callback = function(ctx)
            if client:is_stopped() then
              vim.api.nvim_del_augroup_by_id(group)
              return
            end
            client:notify("$/onDidChangeTsOrJsFile", { uri = vim.uri_from_fname(ctx.match) })
          end,
        })
      end,
    },
    graphql = {
      filetypes = { "graphql", "gql", "svelte", "typescriptreact", "javascriptreact" },
    },
    emmet_ls = {
      filetypes = {
        "html",
        "typescriptreact",
        "javascriptreact",
        "css",
        "sass",
        "scss",
        "less",
        "svelte",
      },
    },
    matlab_ls = {
      cmd = { "python3", "-m", "matlab_language_server" },
      filetypes = { "matlab" },
      root_dir = function(bufnr, on_dir)
        local fname = vim.api.nvim_buf_get_name(bufnr)
        local search_dir = vim.fs.dirname(fname)
        local proj_file = vim.fs.find(function(name)
          return name:match("%.prj$")
        end, { path = search_dir, upward = true })[1]
        if proj_file then
          on_dir(vim.fs.dirname(proj_file))
        else
          local marker = vim.fs.find({ "startup.m", ".git" }, { path = search_dir, upward = true })[1]
          if marker then
            on_dir(vim.fs.dirname(marker))
          end
        end
      end,
    },
    csharp_ls = {},
    rust_analyzer = {},
    jdtls = {},
  }
  local capabilities = require("cmp_nvim_lsp").default_capabilities()
  for name, options in pairs(servers) do
    options.capabilities = capabilities
    vim.lsp.config(name, options)
  end
  vim.lsp.enable(vim.tbl_keys(servers))
end
return M
