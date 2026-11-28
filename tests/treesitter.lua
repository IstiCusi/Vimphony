-- Run from the configuration root with the locked plugins and parsers installed.
vim.opt.rtp:prepend(vim.fn.getcwd())
vim.opt.rtp:append(vim.fn.getcwd() .. "/installations/plugins/nvim-treesitter")
vim.opt.rtp:prepend(vim.fn.getcwd() .. "/installations/treesitter")
require("nvim-treesitter.query_predicates")
require("config.treesitter_queries").setup()
local markdown = vim.treesitter.get_string_parser("```C\nint HELLO;\n```\n", "markdown")
markdown:parse(true)
assert(markdown:children().c, "Markdown code fence did not inject the C parser")
local html =
  vim.treesitter.get_string_parser('<script type="application/ecmascript">var x = 1;</script>', "html")
html:parse(true)
assert(html:children().javascript, "HTML MIME type did not inject JavaScript")
local source = "int HELLO;"
local tree = vim.treesitter.get_string_parser(source, "c"):parse()[1]
local query =
  vim.treesitter.query.parse("c", '((identifier) @name (#kind-eq? @name "identifier") (#downcase! @name))')
local count = 0
for _, _, metadata in query:iter_matches(tree:root(), source, 0, -1) do
  assert(metadata[1].text == "hello")
  count = count + 1
end
assert(count == 1)
local nth = vim.treesitter.query.parse("c", "((primitive_type) @type (#nth? @type 0))")
count = 0
for _ in nth:iter_matches(tree:root(), source, 0, -1) do
  count = count + 1
end
assert(count == 1)
assert(vim.v.errmsg == "", vim.v.errmsg)
print("PASS Markdown/HTML injections and node-list query directives/predicates")
