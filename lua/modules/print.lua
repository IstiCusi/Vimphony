-- Print a snapshot in a private temporary directory; never overwrite project
-- output.tex/output.pdf or interpolate source text into a TeX command stream.
local M = {}
local languages = {
  python = "python",
  rust = "rust",
  c = "c",
  cpp = "cpp",
  bash = "bash",
  sh = "bash",
  javascript = "javascript",
  html = "html",
  css = "css",
  lua = "lua",
  java = "java",
  go = "go",
  haskell = "haskell",
  sql = "sql",
  yaml = "yaml",
  tex = "tex",
  markdown = "markdown",
  xml = "xml",
  zig = "zig",
  pascal = "pascal",
}
local busy = false
function M.print_buffer()
  if busy then
    vim.notify("A print job is already running")
    return
  end
  local language = languages[vim.bo.filetype]
  if not language then
    vim.notify("Printing is not configured for " .. vim.bo.filetype)
    return
  end
  for _, executable in ipairs({ "pdflatex", "lpr" }) do
    if vim.fn.executable(executable) ~= 1 then
      vim.notify("Printing requires '" .. executable .. "'", vim.log.levels.ERROR)
      return
    end
  end
  local directory = vim.fn.tempname()
  vim.fn.mkdir(directory, "p", 448)
  vim.fn.writefile(vim.api.nvim_buf_get_lines(0, 0, -1, false), directory .. "/source.txt")
  vim.fn.writefile({
    "\\documentclass{article}",
    "\\usepackage[utf8]{inputenc}",
    "\\usepackage{minted}",
    "\\usepackage[a4paper,margin=1in]{geometry}",
    "\\begin{document}",
    "\\inputminted[linenos,breaklines]{" .. language .. "}{source.txt}",
    "\\end{document}",
  }, directory .. "/print.tex")
  busy = true
  local function finish(result)
    busy = false
    vim.fn.delete(directory, "rf")
    if result.code == 0 then
      vim.notify("Buffer sent to printer")
    else
      local output = vim.trim((result.stderr or "") .. "\n" .. (result.stdout or ""))
      local lines = vim.split(output, "\n", { plain = true })
      vim.notify(
        "Printing failed:\n" .. table.concat(vim.list_slice(lines, math.max(1, #lines - 14)), "\n"),
        vim.log.levels.ERROR
      )
    end
  end
  local function launch(argv, callback)
    local ok, err = pcall(
      vim.system,
      argv,
      { cwd = directory, text = true, timeout = 60000 },
      function(result)
        vim.schedule(function()
          callback(result)
        end)
      end
    )
    if not ok then
      finish({ code = 1, stderr = tostring(err) })
    end
  end
  launch(
    { "pdflatex", "-halt-on-error", "-interaction=nonstopmode", "-shell-escape", "print.tex" },
    function(result)
      if result.code ~= 0 then
        finish(result)
        return
      end
      launch({ "lpr", directory .. "/print.pdf" }, finish)
    end
  )
end
return M
