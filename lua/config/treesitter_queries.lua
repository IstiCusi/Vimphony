-- The locked nvim-treesitter master branch registers six handlers using the
-- removed `all = false` contract. Neovim 0.12 supplies TSNode[] captures.
-- Re-register only those plugin handlers through the public query API. Preserve
-- the previous last-capture semantics; do not patch global registration APIs.
local M = {}

function M.setup()
  if vim.fn.has("nvim-0.12") == 0 then
    return
  end
  require("nvim-treesitter.query_predicates")
  local query = vim.treesitter.query
  local opts = { force = true }
  local function node(match, capture)
    local nodes = match[capture]
    return nodes and nodes[#nodes]
  end
  query.add_predicate("nth?", function(match, _, _, predicate)
    local current = node(match, predicate[2])
    local index = tonumber(predicate[3])
    if not current or not index or not current:parent() then
      return false
    end
    return current:parent():named_child(index) == current
  end, opts)
  query.add_predicate("kind-eq?", function(match, _, _, predicate)
    local current = node(match, predicate[2])
    return not current or vim.tbl_contains({ unpack(predicate, 3) }, current:type())
  end, opts)
  query.add_predicate("is?", function(match, _, buffer, predicate)
    local current = node(match, predicate[2])
    if not current then
      return true
    end
    local _, _, kind = require("nvim-treesitter.locals").find_definition(current, buffer)
    return vim.tbl_contains({ unpack(predicate, 3) }, kind)
  end, opts)
  query.add_directive("set-lang-from-mimetype!", function(match, _, buffer, predicate, metadata)
    local current = node(match, predicate[2])
    if not current then
      return
    end
    local value = vim.treesitter.get_node_text(current, buffer)
    local aliases = {
      importmap = "json",
      module = "javascript",
      ["application/ecmascript"] = "javascript",
      ["text/ecmascript"] = "javascript",
    }
    local parts = vim.split(value, "/", { plain = true })
    metadata["injection.language"] = aliases[value] or parts[#parts]
  end, opts)
  query.add_directive("set-lang-from-info-string!", function(match, _, buffer, predicate, metadata)
    local current = node(match, predicate[2])
    if not current then
      return
    end
    local value = vim.treesitter.get_node_text(current, buffer):lower()
    local aliases = { ex = "elixir", pl = "perl", sh = "bash", uxn = "uxntal", ts = "typescript" }
    metadata["injection.language"] = vim.filetype.match({ filename = "a." .. value })
      or aliases[value]
      or value
  end, opts)
  query.add_directive("downcase!", function(match, _, buffer, predicate, metadata)
    local id = predicate[2]
    local current = node(match, id)
    if not current then
      return
    end
    local text = vim.treesitter.get_node_text(current, buffer, { metadata = metadata[id] }) or ""
    metadata[id] = metadata[id] or {}
    metadata[id].text = text:lower()
  end, opts)
end

return M
