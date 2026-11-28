return {
  "linux-cultist/venv-selector.nvim",
  branch = "main",
  config = function()
    require("venv-selector").setup({
      search = {
        find_code_venvs = {
          command = "$FD '^python[0-9.]*$' ~/.pyenv/versions --type x --exclude '*/pkgs/*'",
        },
      },
      options = {
        on_venv_activate_callback = function()
          require("config.paths").python(vim.api.nvim_get_current_buf())
        end,
      },
    })
  end,
  ft = "python",
  cmd = "VenvSelect",
}
