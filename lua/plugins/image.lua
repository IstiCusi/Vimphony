return {
  "3rd/image.nvim",
  ft = { "norg", "markdown" }, -- ← wird nur bei .norg-Dateien geladen
  dependencies = { "nvim-lua/plenary.nvim" },
  config = function()
    local ok, image = pcall(require, "image")
    if not ok then
      vim.notify("image.nvim konnte nicht geladen werden", vim.log.levels.WARN)
      return
    end

    local success, err = pcall(function()
      image.setup({
        backend = "kitty",
        processor = "magick_cli",
        max_width = 80,
        max_height = 20,
        only_render_at_cursor = false,
        integrations = {
          markdown = {
            enabled = true, -- ← WICHTIG
            resolve_image_path = function(doc_path, img_path, fallback)
              return fallback(doc_path, img_path)
            end,
          },
          neorg = {
            enabled = true,
            filetypes = { "norg" },
            clear_in_insert_mode = true,
            download_remote_images = true,
          },
        },
        window_overlap_clear_enabled = true,
      })
    end)

    if not success then
      vim.notify("image.nvim setup fehlgeschlagen: " .. err, vim.log.levels.ERROR)
    end
  end,
}
