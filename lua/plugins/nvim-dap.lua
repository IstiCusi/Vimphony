return {
  {
    "mfussenegger/nvim-dap",
    ft = { "c", "cpp", "zig" },
    config = function()
      local dap = require("dap")

      dap.adapters.cppdbg = {
        id = "cppdbg",
        type = "executable",
        command = "/home/phonon/Development/tools/OpenDebugAD7/extension/debugAdapters/bin/OpenDebugAD7",
        options = { initialize_timeout_sec = 20 },
      }

      dap.adapters.gdb = {
        id = "gdb",
        type = "executable",
        command = "/home/phonon/Development/tools/binutils-gdb/gdb/gdb",
        -- nvim-dap speaks DAP directly. MI is used by OpenDebugAD7 internally.
        args = { "--quiet", "--interpreter=dap" },
        options = { initialize_timeout_sec = 10 },
      }

      dap.configurations.c = {
        {
          name = "Launch C binary (OpenDebugAD7)",
          type = "cppdbg",
          request = "launch",
          program = function()
            return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/test_c", "file")
          end,
          cwd = "${workspaceFolder}",
          stopAtEntry = true,
          setupCommands = require('config.debug_terminal').commands(),
          args = {},
        },
      }

      dap.configurations.zig = {
        {
          name = "Launch Zig executable (OpenDebugAD7)",
          type = "cppdbg",
          request = "launch",
          program = function()
            return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/zig-out/bin/", "file")
          end,
          cwd = "${workspaceFolder}",
          stopAtEntry = true,
          setupCommands = require('config.debug_terminal').commands(),
          args = {},
        },
      }

      dap.configurations.cpp = dap.configurations.c
      require('config.debug_controls').setup(dap)
      require("keymaps").refresh_debug()
    end,
  },
  {
    "rcarriga/nvim-dap-ui",
    dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
    config = function()
      local dapui = require("dapui")
      require("config.debug_variables").install(require("dap"))
      local controls = require('config.debug_controls')
      local repl_element = require('config.debug_repl').register(require('dap'), dapui)
      dapui.setup({
        wrap = true,
        expand_lines = false,
        select_window = controls.source_window,
        icons = { expanded = '▾', collapsed = '▸', current_frame = '▶' },
        controls = { element = repl_element, icons = { play = '▶', pause = 'Ⅱ', step_into = '↓', step_over = '↷',
          step_out = '↑', step_back = '↶', run_last = '↻', terminate = '■', disconnect = '×' } },
        layouts = {
          { elements = { { id = 'scopes', size = 0.35 }, { id = 'breakpoints', size = 0.15 },
              { id = 'stacks', size = 0.30 }, { id = 'watches', size = 0.20 } }, size = 0.20, position = 'left' },
          { elements = { { id = repl_element, size = 0.60 }, { id = 'console', size = 0.40 } }, size = 0.25, position = 'bottom' },
        },
      })
      controls.setup_ui(dapui)
    end,
  },
}
