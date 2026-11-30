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
      require("keymaps").refresh_debug()
    end,
  },
  {
    "rcarriga/nvim-dap-ui",
    dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
    config = function()
      require("dapui").setup()
      local dap = require("dap")
      local dapui = require("dapui")
      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
        require("keymaps").refresh_debug()
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
        vim.schedule(require("keymaps").refresh_debug)
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close()
        vim.schedule(require("keymaps").refresh_debug)
      end
    end,
  },
}
