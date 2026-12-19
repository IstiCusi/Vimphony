-- Personal keybindings and Which-Key presentation
--
-- Edit key choices, English descriptions and menu icons in this file.
-- <leader> is Space; config/options.lua sets it before this module is loaded.
-- A window is a visible pane, a buffer is an open document, and a tab is a
-- window layout. The navigation sections below intentionally distinguish them.
--
-- Registration has three owners: setup() installs global keys, Lazy consumes
-- plugin key tables, and replace() maintains contextual buffer-local keys.
-- Keep action implementations in config/actions.lua or their owning module.
-- doc/guides/KEYS.md and F1 describe usage; comments here explain how to maintain it.
local M = {}
-- Defer module loading until a shortcut is used. Merely listing a key must
-- not start its plugin or change the current buffer.
local function action(name)
  return function(...)
    return require("config.actions")[name](...)
  end
end
local function call(module, name, ...)
  local args = { ... }
  return function()
    return require(module)[name](unpack(args))
  end
end
-- Each entry carries its keys, action, visible description and mode.
-- Default: Normal mode. "x" means Visual, "i" Insert, "t" terminal input.
local function key(lhs, rhs, desc, mode)
  return { lhs, rhs, desc = desc, mode = mode or "n" }
end

---  ---------------------------- Which-Key groups ----------------------------
-- These labels and icons describe prefixes; they do not create actions.
-- Retain the original personal symbols on their corresponding groups.
-- Space GG keeps the original empty-buffer action; Gb/Gc/... are debugger keys.
-- Sharing the G prefix does not create a mapping conflict.
M.groups = {
  { "gr", group = "LSP symbol actions", icon = "🔍" },
  { "gra", desc = "Code actions", icon = "🛠️" },
  { "gri", desc = "Find implementations", icon = "🚀" },
  { "grn", desc = "Rename symbol", icon = "✏️" },
  { "grr", desc = "Find references", icon = "🔗" },
  { "<leader>b", group = "Buffers", icon = "🗂️" },
  { "<leader>c", group = "Code", icon = "🩹" },
  { "<leader>e", group = "Explorer", icon = "📂" },
  { "<leader>f", group = "Find", icon = "🔍" },
  { "<leader>G", group = "Empty buffer and debug", icon = "🗑️" },
  { "<leader>h", group = "Git", icon = "🌱" },
  { "<leader>K", group = "C/C++ profiles", icon = "🧰" },
  {
    "<leader>k", group = "KickAssembler", icon = "🕹️",
    cond = function() return vim.bo.filetype == "kickass" end,
  },
  { "<leader>m", group = "Window", icon = "🔳" },
  { "<leader>n", group = "Tools and toggles", icon = "⏻" },
  { "<leader>o", group = "Notes", icon = "🗒️" },
  { "<leader>p", group = "Docpair", icon = "📖" },
  { "<leader>r", group = "Refactor", icon = "🔨" },
  { "<leader>s", group = "Surround", icon = "🌀" },
  { "<leader>t", group = "Tabs and terminal", icon = "📑" },
  { "<leader>w", group = "Sessions", icon = "💾" },
  { "<leader>W", group = "Wiki", icon = "📚" },
  { "<leader>x", group = "Diagnostics and lists", icon = "⚠️" },
}


---  ---------------------- Icons for individual actions ----------------------
-- Match existing descriptions rather than registering additional shortcuts.
-- This preserves the original icons on the current keys after the cleanup:
-- e.g. Rename symbol is Space rn, and Empty buffer remains Space GG.
-- A rule only decorates an existing menu item; it cannot expose an unavailable
-- LSP action or load Clective in a Java buffer. Update its pattern if renaming
-- the matching English description below. Patterns use Lua pattern syntax.
M.which_key_icons = {
  { pattern = "^leap to target$", icon = "🦘" },
  { pattern = "^empty buffer %(keep clipboard%)$", icon = "🗑️" },
  { pattern = "^open directory", icon = "🛢️" },
  { pattern = "^align text$", icon = "📏" },
  { pattern = "^code actions$", icon = "🛠️" },
  { pattern = "^find implementations$", icon = "🚀" },
  { pattern = "^rename symbol$", icon = "✏️" },
  { pattern = "^find references$", icon = "🔗" },
}

---  --------------------------- Window navigation ----------------------------
-- Ctrl+h/j/k/l move between panes, including Docpair and file browsers.
-- vim-tmux-navigator also handles a tmux boundary when running inside tmux.
M.navigation = {
  key("<C-h>", "<cmd>TmuxNavigateLeft<CR>", "Focus window left"),
  key("<C-j>", "<cmd>TmuxNavigateDown<CR>", "Focus window below"),
  key("<C-k>", "<cmd>TmuxNavigateUp<CR>", "Focus window above"),
  key("<C-l>", "<cmd>TmuxNavigateRight<CR>", "Focus window right"),
  key("<C-\\>", "<cmd>TmuxNavigatePrevious<CR>", "Focus previous window"),
}
---  ----------------------------- Global actions -----------------------------
-- These keys remain available when the buffer or filetype changes. Contextual
-- browser actions may override K/F1 locally, while source buffers keep them.
M.global = {
  key("K", call("config.help", "symbol"), "Show context information"),
  key("<F1>", call("config.help", "overview"), "Show configuration help"),
  key("<F1>", "<Esc><cmd>lua require('config.help').overview()<CR>", "Show configuration help", { "i", "x" }),
  key("<S-F1>", call("config.help", "editor"), "Show Neovim help"),
  key("<S-F1>", "<Esc><cmd>help<CR>", "Show Neovim help", { "i", "x" }),
  key("<leader>?", call("config.help", "keybindings"), "Find active keybindings"),
  -- Closing buffers and terminal entry
  key("ZX", "ZQ", "Quit without saving"),
  key("<C-c>", "<cmd>bdelete<CR>", "Close buffer"),
  key("<C-c>", "<cmd>bdelete!<CR>", "Close terminal buffer", "t"),
  key("<leader>nt", "<cmd>terminal<CR>", "Open terminal"),
  key("<leader>tt", "<cmd>ToggleTerm<CR>", "Toggle terminal"),
  key("<leader><leader>", "<Plug>(leap)", "Leap to target", { "n", "x", "o" }),
  -- Clean buffer without changing clipboard -----------------------------------
  key("<leader>GG", 'gg"_dG', "Empty buffer (keep clipboard)"),
  key("<leader>be", 'gg"_dG', "Empty buffer (keep clipboard)"),
  -- Command line and escape alternatives
  key(";", ":", "Enter command line"),
  key("jk", "<Esc>", "Leave insert mode", "i"),
  key("jj", "<Esc>", "Leave insert mode", "i"),
  key("<Esc>", [[<C-\><C-n>]], "Leave terminal input", "t"),
  key("jj", [[<C-\><C-n>]], "Leave terminal input", "t"),
  -- Buffers use Space+Tab; tab layouts use bare Tab (Normal mode).
  key("<leader><S-Tab>", "<cmd>bprevious<CR>", "Previous buffer"),
  key("<leader><Tab>", "<cmd>bnext<CR>", "Next buffer"),
  key("<S-Tab>", "<cmd>tabprevious<CR>", "Previous tab"),
  key("<Tab>", "<cmd>tabnext<CR>", "Next tab"),
  key("<leader>to", "<cmd>tabnew<CR>", "Open new tab"),
  key("<leader>tc", "<cmd>tabclose<CR>", "Close tab"),
  key("<leader>tf", action("find_in_tab"), "Find file in new tab"),
  -- Directory and tree browsers
  key("-", action("oil_open"), "Open directory"),
  key("<leader>-", action("oil_split"), "Open directory in split"),
  key("<leader>ee", "<cmd>NvimTreeToggle<CR>", "Toggle file tree"),
  -- Sessions: save/restore/delete retain their lowercase w prefix.
  key("<leader>wr", "<cmd>AutoSession restore<CR>", "Restore session"),
  key("<leader>ws", "<cmd>AutoSession save<CR>", "Save session"),
  key("<leader>wd", "<cmd>AutoSession delete<CR>", "Delete session"),
  -- Editing aids, display toggles and formatting
  key("<leader>nl", "<cmd>IBLToggle<CR>", "Toggle indent guides"),
  key("<leader>nh", action("toggle_search"), "Toggle search highlighting"),
  key("<leader>nn", 'f"i\\n<Esc>', "Insert escaped newline in string"),
  key("<leader>nz", "<cmd>set foldenable!<CR>", "Toggle folds"),
  key("<leader>nd", call("toggle_lsp_diagnostics", "toggle_diagnostics"), "Toggle diagnostic display"),
  key("dc", call("modules.delete-comment", "delete_comment"), "Delete comment"),
  key("<leader>cf", call("config.compat", "format"), "Format buffer or selection", { "n", "v" }),
  key("<A-d>", "<Plug>(VM-Find-Under)", "Select matching word with multiple cursors"),
  key("ga", "<Plug>(EasyAlign)", "Align text", { "n", "x" }),
  key("<leader>cp", action("toggle_copilot"), "Toggle Copilot"),
  key("<leader>np", action("print_buffer"), "Print buffer"),
  -- Notes and formula views
  key("<leader>oo", "<cmd>Neorg index<CR>", "Open Neorg index"),
  key("<leader>op", call("nabla", "popup", { border = "single" }), "Preview formula"),
  key("<leader>or", call("nabla", "toggle_virt"), "Toggle formula rendering"),
  -- Command output and file/link navigation
  key("<C-0>", action("capture_command"), "Copy command output to clipboard"),
  key("gF", action("open_or_create_file"), "Open referenced file or create buffer"),
  key("gx", call("config.links", "open"), "Open link or local file"),
  -- Harpoon bookmarks; numbered jumps are added just below this table.
  key("<leader>`", action("harpoon_add"), "Add file to Harpoon"),
  key("<leader>~", action("harpoon_menu"), "Open Harpoon menu"),
}
for i = 1, 4 do
  M.global[#M.global + 1] = key("<leader>" .. i, function()
    require("harpoon"):list():select(i)
  end, "Open Harpoon file " .. i)
end

-- Lazy consumes these tables. Do not register the same keys a second time.
---  -------------------------- File and text search --------------------------
M.telescope = {
  key("<leader>ff", "<cmd>Telescope find_files<CR>", "Find files"),
  key("<leader>fr", "<cmd>Telescope oldfiles<CR>", "Find recent files"),
  key("<leader>fs", "<cmd>Telescope live_grep<CR>", "Search project text"),
  key("<leader>fc", "<cmd>Telescope grep_string<CR>", "Find word under cursor"),
  key("<leader>fb", "<cmd>Telescope buffers<CR>", "Find open buffers"),
  key("<leader>ft", "<cmd>TodoTelescope<CR>", "Find TODO comments"),
}
---  --------------------- Docpair: source/document pair ----------------------
-- Space pp opens an existing sidecar or the comment view; Space pm cycles views.
-- Ctrl+h/l only changes focus. History keys follow links inside the same pair.
M.docpair = {
  key("<leader>pp", call("config.docpair", "open"), "Open documentation pair"),
  key("<leader>pm", "<cmd>DocumentedView<CR>", "Next documentation view"),
  key("<leader>pa", "<cmd>DocumentedAdd<CR>", "Open or add documentation"),
  key("<leader>ps", "<cmd>DocumentedSource<CR>", "Toggle source comments"),
  key("<leader>pq", "<cmd>DocumentedClose<CR>", "Close documentation pair"),
  key("<leader>pb", "<cmd>DocumentedBack<CR>", "Previous documentation link"),
  key("<leader>pf", "<cmd>DocumentedForward<CR>", "Next documentation link"),
}
-- Disable overlapping plugin defaults. gx and Ctrl+left-click are the shared
-- link actions; keep the remaining Docpair choices in M.docpair above.
M.docpair_local = {
  cycle = false, create = false, source = false,
  follow = "gx", follow_mouse = "<C-LeftMouse>",
}
---  -------------------------- Surround operations ---------------------------
-- Keep sc for changing a pair and sl for the current line/selected lines.
-- Example: on alpha, Space sl then ) gives (alpha); Space sc then )] gives [alpha].
-- Insert-mode surround shortcuts stay disabled in the plugin specification,
-- preserving the original preference to avoid extra input latency.
M.surround = {
  key("<leader>ss", "<Plug>(nvim-surround-normal)", "Surround motion"),
  key("<leader>sl", "<Plug>(nvim-surround-normal-cur)", "Surround current line"),
  key("<leader>sv", "<Plug>(nvim-surround-visual)", "Surround selection", "x"),
  key("<leader>sl", "<Plug>(nvim-surround-visual-line)", "Surround selected lines", "x"),
  key("<leader>sd", "<Plug>(nvim-surround-delete)", "Delete surrounding pair"),
  key("<leader>sc", "<Plug>(nvim-surround-change)", "Change surrounding pair"),
}
---  ---------------------- Diagnostics and result lists ----------------------
-- Trouble displays results; these keys do not enable diagnostic reporting.
M.trouble = {
  key("<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", "Toggle project diagnostics"),
  key("<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", "Toggle buffer diagnostics"),
  key("<leader>cs", "<cmd>Trouble symbols toggle focus=false<CR>", "Toggle symbol outline"),
  key("<leader>cl", "<cmd>Trouble lsp toggle focus=false win.position=right<CR>", "Toggle LSP results"),
  key("<leader>xL", "<cmd>Trouble loclist toggle<CR>", "Toggle location list"),
  key("<leader>xQ", "<cmd>Trouble qflist toggle<CR>", "Toggle quickfix list"),
  key("<leader>xt", "<cmd>Trouble todo toggle<CR>", "Toggle TODO list"),
}
---  ------------------------ Small plugin interfaces -------------------------
-- These tables are also consumed by their plugin specs, not by setup().
M.maximizer = { key("<leader>mm", "<cmd>MaximizerToggle!<CR>", "Toggle maximized window") }
M.lazygit = { key("<leader>hg", "<cmd>LazyGit<CR>", "Open LazyGit") }
M.wiki_index = { key("<leader>ow", "<cmd>VimwikiIndex<CR>", "Open Vimwiki index") }
-- Retain Vimwiki's original w prefix. In a wiki, wr/wd mean rename/delete;
-- outside a wiki they restore/delete a session. Wr/Wd remain optional aliases.
M.wiki_prefix = "<leader>w"
-- Alt is shared by text movement and the existing multi-cursor selection.
M.move_modifier = "A"
M.vm = { ["Find Under"] = "<A-d>", ["Find Subword Under"] = "<A-d>" }
---  ---------------------------- Syntax selection ----------------------------
-- Ctrl+Space starts/expands a node selection; Backspace shrinks it.
-- In Insert mode, completion owns Ctrl+Space instead (see M.cmp).
M.treesitter = {
  init_selection = "<C-Space>",
  node_incremental = "<C-Space>",
  scope_incremental = false,
  node_decremental = "<BS>",
}
---  -------------- KickAssembler and Copilot plugin-owned keys ---------------
-- KickAssembler keys are installed only in kickass buffers. Copilot key choices
-- do not turn the service on; the existing startup state remains OFF.
M.kickass = { assemble = "<leader>ka", run = "<leader>kr", libinstall = "<leader>kl" }
M.copilot = {
  panel = { jump_prev = false, jump_next = false, accept = "<C-A-CR>", refresh = "<C-A-r>", open = "<C-A-o>" },
  suggestion = { accept = "<C-A-a>", next = "<C-A-j>", prev = "<C-A-k>", dismiss = "<C-A-x>" },
}
---  ------------------ Auxiliary buffer and editing actions ------------------
-- q closes only scratch/help windows; source buffers retain macro recording.
M.scratch = { key("q", "<cmd>quit<CR>", "Close scratch window") }
M.todo = {
  key("]t", call("todo-comments", "jump_next"), "Next TODO comment"),
  key("[t", call("todo-comments", "jump_prev"), "Previous TODO comment"),
}
M.substitute = {
  key("gs", call("substitute", "operator"), "Substitute motion"),
  key("gS", call("substitute", "line"), "Substitute line"),
  key("gs", call("substitute", "visual"), "Substitute selection", "x"),
}
---  --------------------- C/C++ profiles and SDK headers ---------------------
-- These entries are buffer-local to C and C++. Space Kc selects the project
-- profile; Space Kb selects a file override. Clective owns profile persistence
-- and the selected language/include paths; generic LSP keys are managed below.
M.clective = {
  key("<leader>Kc", "<cmd>ClectiveProfile<CR>", "Select project C/C++ profile"),
  key("<leader>Kb", "<cmd>ClectiveProfile!<CR>", "Select file C/C++ profile"),
  key("<leader>Ki", "<cmd>ClectiveInfo<CR>", "Show effective C/C++ settings"),
  key("<leader>Ks", "<cmd>ClectiveSwitch<CR>", "Switch source and header"),
  key("<leader>Kr", "<cmd>ClectiveRefresh<CR>", "Refresh include paths"),
  key("<leader>Ko", "<cmd>Telescope lsp_document_symbols<CR>", "Find document symbols"),
  key("<leader>Kw", "<cmd>Telescope lsp_dynamic_workspace_symbols<CR>", "Find workspace symbols"),
  key("<leader>Kp", "<cmd>ClectiveIndex<CR>", "Index C/C++ project"),
  key("<leader>fi", call("clective", "browse"), "Find SDK header"),
  key("<leader>fm", call("config.help", "manual"), "Show C/C++ manual page"),
  key("gf", action("open_include"), "Open included or referenced file"),
}
---  ------------------ Python documentation and environment ------------------
-- K still prefers LSP hover. Space fm explicitly requests local documentation
-- using the selected interpreter; Space fd keeps the browser lookup.
M.python = {
  key("<leader>k", vim.lsp.buf.hover, "Show Python LSP hover"),
  key("<leader>fm", call("config.help", "manual"), "Show Python manual documentation"),
  key("<leader>fd", action("python_docs"), "Find Python documentation in browser"),
  key("<leader>nv", "<cmd>VenvSelect<CR>", "Select Python environment"),
}
---  ---------------------- Neorg task and list editing -----------------------
-- Opening notes is global, but these editing keys belong only to norg buffers.
M.neorg = {
  key("<leader>oc", "<Plug>(neorg.qol.todo-items.todo.task-cycle)", "Cycle task state"),
  key("<leader>om", "<Plug>(neorg.looking-glass.magnify-code-block)", "Edit embedded code block"),
  key("<leader>od", "<Plug>(neorg.tempus.insert-date)", "Insert date"),
  key("<leader>oi", "<Plug>(neorg.pivot.list.invert)", "Invert list"),
  key("<leader>ol", "<Plug>(neorg.pivot.list.toggle)", "Toggle list type"),
}
for _, item in ipairs({
  { "a", "ambiguous" },
  { "c", "cancelled" },
  { "d", "done" },
  { "h", "on-hold" },
  { "i", "important" },
  { "p", "pending" },
  { "r", "recurring" },
  { "u", "undone" },
}) do
  M.neorg[#M.neorg + 1] = key(
    "<leader>ot" .. item[1],
    "<Plug>(neorg.qol.todo-items.todo.task-" .. item[2] .. ")",
    "Mark task " .. item[2]
  )
end
---  ---------------------------- Vimwiki editing -----------------------------
-- Native Space wr/wd keep their original wiki meaning in wiki buffers.
-- These uppercase aliases are additional; they do not replace the defaults.
M.wiki = {
  -- Explicit local overrides retain the original Vimwiki behavior even when
  -- its hasmapto() check sees the optional uppercase aliases first.
  key("<leader>wr", "<Plug>VimwikiRenameFile", "Rename wiki file"),
  key("<leader>wd", "<Plug>VimwikiDeleteFile", "Delete wiki file"),
  key("<leader>Wr", "<Plug>VimwikiRenameFile", "Rename wiki file"),
  key("<leader>Wd", "<Plug>VimwikiDeleteFile", "Delete wiki file"),
}
M.context_overrides = {
  vimwiki = { ["<leader>wr"] = true, ["<leader>wd"] = true },
}
---  ---------------------------- Debugger actions ----------------------------
-- refresh_debug() exposes these for configured filetypes or an active session.
M.debug = {
  key("<leader>Gb", call("config.debug_controls", "toggle_breakpoint"), "Toggle breakpoint"),
  key("<leader>Gc", call("config.debug_controls", "play"), "Debug: start / continue / pause"),
  key("<leader>Go", call("config.debug_controls", "step_over"), "Step over"),
  key("<leader>Gi", call("config.debug_controls", "step_into"), "Step into"),
  key("<leader>GO", call("config.debug_controls", "step_out"), "Step out"),
  key("<leader>Gp", call("config.debug_controls", "project_step"), "Step to project code"),
  key("<leader>Gq", call("config.debug_controls", "stop"), "Stop debugging or preparation"),
  key("<leader>Gu", call("config.debug_controls", "open"), "Show debugger windows"),
  key("<leader>GU", call("config.debug_controls", "close"), "Hide debugger windows (keep debugging)"),
}
---  ------------- Context-specific manual and assembler actions --------------
-- Space fm has one consistent purpose, with a provider selected by filetype.
M.kickass_keys = {
  key(M.kickass.assemble, call("kicknvim", "assemble_current_file"), "Assemble with KickAss"),
  key(M.kickass.run, call("kicknvim", "run_prg"), "Run PRG with VICE"),
  key(M.kickass.libinstall, call("kicknvim", "install_or_update_libs"), "Install/Update KickAsm libraries"),
  key("<leader>fm", call("config.help", "manual"), "Show 6502 instruction manual"),
}
M.shell = { key("<leader>fm", call("config.help", "manual"), "Show command manual page") }
M.help = { key("q", "<cmd>quit<CR>", "Close help window") }
---  --------------------------- Filetype ownership ---------------------------
-- setup() applies one matching table and removes only the previous owned maps
-- when a buffer changes type. Add a language here rather than creating another
-- FileType callback in its plugin spec.
M.filetypes = {
  c = M.clective,
  cpp = M.clective,
  python = M.python,
  norg = M.neorg,
  vimwiki = M.wiki,
  kickass = M.kickass_keys,
  sh = M.shell,
  bash = M.shell,
  zsh = M.shell,
  help = M.help,
}

-- Plugin-owned input interfaces still obtain their key choices from this file.
---  ------------------------- Oil directory browser --------------------------
-- Release Ctrl+h/j/k/l from Oil defaults so pane navigation stays consistent.
-- Space eh/er provide horizontal opening and refresh; Space ep opens Docpair.
function M.oil()
  local maps = {
    ["<F1>"] = { "actions.show_help", mode = "n", desc = "Show directory browser help" },
    ["K"] = { "actions.preview", mode = "n", desc = "Preview selected file" },
    ["<C-h>"] = false,
    ["<C-j>"] = false,
    ["<C-k>"] = false,
    ["<C-l>"] = false,
    ["<leader>eh"] = {
      "actions.select",
      opts = { horizontal = true },
      mode = "n",
      desc = "Open in horizontal split",
    },
    ["<leader>er"] = { "actions.refresh", mode = "n", desc = "Refresh directory" },
    ["<leader>ep"] = {
      callback = call("docpair.integrations.oil", "open"),
      mode = "n", desc = "Open with Docpair",
    },
  }
  return maps
end
---  ------------------------------- Nvim-tree --------------------------------
-- Start with the plugin defaults, then apply the personal help/navigation keys.
-- K shows file information; gK/gJ retain first/last sibling navigation.
function M.nvimtree(buffer)
  local api = require("nvim-tree.api")
  api.config.mappings.default_on_attach(buffer)
  M.apply({
    key("<C-t>", api.tree.change_root_to_parent, "Go to parent directory"),
    key("?", api.tree.toggle_help, "Show file tree help"),
    key("<F1>", api.tree.toggle_help, "Show file tree help"),
    key("K", api.node.show_info_popup, "Show selected file information"),
    key("gK", api.node.navigate.sibling.first, "Go to first sibling"),
    key("gJ", api.node.navigate.sibling.last, "Go to last sibling"),
  }, buffer)
  M.apply(M.navigation, buffer)
end
---  ------------------------- Telescope picker input -------------------------
-- Ctrl+j/k navigate picker results in Insert mode. Normal-mode pane navigation
-- outside a picker remains Ctrl+h/j/k/l; F1 explains the active picker controls.
function M.telescope_input()
  local a = require("telescope.actions")
  return {
    i = {
      ["<F1>"] = a.which_key,
      ["<C-k>"] = a.move_selection_previous,
      ["<C-j>"] = a.move_selection_next,
      ["<C-q>"] = {
        function(buf)
          a.send_selected_to_qflist(buf)
          require("trouble").open("qflist")
        end,
        type = "action",
        opts = { desc = "Send selected results to Quickfix and open Trouble" },
      },
      ["<C-t>"] = {
        require("trouble.sources.telescope").open,
        type = "action",
        opts = { desc = "Open results in Trouble" },
      },
    },
    n = { q = a.close, ["<F1>"] = a.which_key },
  }
end
---  ------------------------ Completion and snippets -------------------------
-- Tab/Shift+Tab choose completion entries or move through snippet placeholders;
-- otherwise they preserve the original key behavior through fallback().
-- Enter uses select=false: confirm the current selection without forcing the
-- first entry when there is no selection.
function M.cmp()
  local cmp, snippet = require("cmp"), require("luasnip")
  return cmp.mapping.preset.insert({
    ["<C-k>"] = cmp.mapping.select_prev_item(),
    ["<C-j>"] = cmp.mapping.select_next_item(),
    ["<C-b>"] = cmp.mapping.scroll_docs(-4),
    ["<C-f>"] = cmp.mapping.scroll_docs(4),
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<C-e>"] = cmp.mapping.abort(),
    ["<CR>"] = cmp.mapping.confirm({ select = false }),
    ["<Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_next_item()
      elseif snippet.expand_or_jumpable() then
        snippet.expand_or_jump()
      else
        fallback()
      end
    end, { "i", "s" }),
    ["<S-Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_prev_item()
      elseif snippet.jumpable(-1) then
        snippet.jump(-1)
      else
        fallback()
      end
    end, { "i", "s" }),
  })
end
---  ------------------------------- Git hunks --------------------------------
-- Gitsigns calls this only for attached buffers. Visual staging/resetting uses
-- the selection range; Normal mode acts on the current hunk.
function M.git(buffer)
  local gs = require("gitsigns")
  M.apply({
    key("]h", function()
      gs.nav_hunk("next")
    end, "Next Git hunk"),
    key("[h", function()
      gs.nav_hunk("prev")
    end, "Previous Git hunk"),
    key("<leader>hs", gs.stage_hunk, "Stage hunk"),
    key("<leader>hr", gs.reset_hunk, "Reset hunk"),
    key("<leader>hs", function()
      gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Stage selected hunk", "v"),
    key("<leader>hr", function()
      gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Reset selected hunk", "v"),
    key("<leader>hS", gs.stage_buffer, "Stage buffer"),
    key("<leader>hR", gs.reset_buffer, "Reset buffer hunks"),
    key("<leader>hu", gs.undo_stage_hunk, "Undo staging hunk"),
    key("<leader>hp", gs.preview_hunk, "Preview hunk"),
    key("<leader>hb", function()
      gs.blame_line({ full = true })
    end, "Show line blame"),
    key("<leader>hB", gs.toggle_current_line_blame, "Toggle line blame"),
    key("<leader>hd", gs.diffthis, "Diff against index"),
    key("<leader>hD", function()
      gs.diffthis("~")
    end, "Diff against previous commit"),
    key("ih", ":<C-U>Gitsigns select_hunk<CR>", "Select Git hunk", { "o", "x" }),
  }, buffer)
end

-- Registration uses buffer-local maps; switching buffers never deletes global maps.
function M.apply(entries, buffer)
  for _, entry in ipairs(entries) do
    vim.keymap.set(
      entry.mode or "n",
      entry[1],
      entry[2],
      { buffer = buffer, desc = entry.desc, silent = true }
    )
  end
end
---  ------------------------- Contextual replacement -------------------------
-- Track maps per buffer and owner (filetype, LSP, debugger). Before deleting a
-- previous map, check that its buffer-local description still belongs to us.
-- A later mapping installed by another feature must not be removed here.
local owned = {}
local function replace(owner, buffer, entries)
  owned[buffer] = owned[buffer] or {}
  for _, old in ipairs(owned[buffer][owner] or {}) do
    for _, mode in ipairs(type(old.mode) == "table" and old.mode or { old.mode or "n" }) do
      local mapping = vim.api.nvim_buf_call(buffer, function()
        return vim.fn.maparg(old[1], mode, false, true)
      end)
      if mapping.buffer == 1 and mapping.desc == old.desc then
        pcall(vim.keymap.del, mode, old[1], { buffer = buffer })
      end
    end
  end
  M.apply(entries, buffer)
  owned[buffer][owner] = entries
  -- Which-Key caches its triggers. Refresh after a local map change so the
  -- delayed Space menu works immediately in the Docpair source pane as well.
  require("config.compat").refresh_which_key(buffer)
end
---  ---------------------------- LSP capabilities ----------------------------
-- Build keys from all attached clients, not from a hard-coded language list.
-- During LspDetach, exclude the departing client while retaining capabilities
-- offered by another client. K/F1 remain global even when no LSP is attached.
function M.lsp(buffer, excluded_client)
  local clients = vim.lsp.get_clients({ bufnr = buffer })
  local entries = {}
  local function supports(method)
    for _, client in ipairs(clients) do
      if client.id ~= excluded_client and client:supports_method(method, buffer) then
        return true
      end
    end
    return false
  end
  local function add(method, entry)
    if supports(method) then
      entries[#entries + 1] = entry
    end
  end
  add("textDocument/references", key("gR", "<cmd>Telescope lsp_references<CR>", "Find references"))
  add("textDocument/declaration", key("gD", vim.lsp.buf.declaration, "Go to declaration"))
  add("textDocument/definition", key("gd", "<cmd>Telescope lsp_definitions<CR>", "Find definitions"))
  add(
    "textDocument/implementation",
    key("gi", "<cmd>Telescope lsp_implementations<CR>", "Find implementations")
  )
  add(
    "textDocument/typeDefinition",
    key("gt", "<cmd>Telescope lsp_type_definitions<CR>", "Find type definitions")
  )
  add("textDocument/codeAction", key("<leader>ca", vim.lsp.buf.code_action, "Code actions", { "n", "v" }))
  add("textDocument/rename", key("<leader>rn", vim.lsp.buf.rename, "Rename symbol"))
  add(
    "textDocument/documentSymbol",
    key("<leader>co", "<cmd>Telescope lsp_document_symbols<CR>", "Find document symbols")
  )
  add(
    "workspace/symbol",
    key("<leader>cw", "<cmd>Telescope lsp_dynamic_workspace_symbols<CR>", "Find workspace symbols")
  )
  if #clients > (excluded_client and 1 or 0) then
    entries[#entries + 1] = key("<leader>rs", action("restart_lsp"), "Restart buffer language servers")
  end
  replace("lsp", buffer, entries)
end
---  ------------------------- Diagnostic navigation --------------------------
-- These actions stay available independently of diagnostic display visibility.
M.diagnostics = {
  key("<leader>D", "<cmd>Telescope diagnostics bufnr=0<CR>", "Find buffer diagnostics"),
  key("<leader>d", vim.diagnostic.open_float, "Show line diagnostics"),
  key("[d", function()
    vim.diagnostic.jump({ count = -1 })
  end, "Previous diagnostic"),
  key("]d", function()
    vim.diagnostic.jump({ count = 1 })
  end, "Next diagnostic"),
}
-- Refresh debugger ownership after configuration/session changes.
function M.refresh_debug(buffer)
  local dap = package.loaded.dap
  if not dap then
    return
  end
  for _, buffer in ipairs(buffer and { buffer } or vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buffer) then
      local controls = package.loaded['config.debug_controls']
      local available = controls and controls.available(buffer) or dap.session() or dap.configurations[vim.bo[buffer].filetype]
      replace("debug", buffer, available and M.debug or {})
    end
  end
end
---  ------------------------- Startup and lifecycle --------------------------
-- Install global maps once; keep later language/server changes buffer-local.
-- Schedule navigation after filetype setup so browser defaults cannot steal
-- the four pane-navigation keys. BufWipeout releases the ownership records.
function M.setup()
  M.apply(M.global)
  M.apply(M.navigation)
  M.apply(M.diagnostics)
  local group = vim.api.nvim_create_augroup("PhononKeys", { clear = true })
  if require("config.compat").is_termux() then
    vim.keymap.set("c", "`", function()
      -- A mapped <Esc> can execute an Ex command. Ctrl-C discards it.
      return vim.fn.getcmdtype() == ":" and "<C-c>" or "`"
    end, { expr = true, nowait = true, desc = "Termux: cancel Ex command" })
    local function bind_escape(buf)
      if vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_buf_is_loaded(buf) then
        vim.keymap.set("i", "`", "<Esc>", { buffer = buf, nowait = true, desc = "Termux-Esc" })
      end
    end
    bind_escape(vim.api.nvim_get_current_buf())
    -- Insert-mode plugins may install a buffer-local mapping on first use.
    vim.api.nvim_create_autocmd({ "BufEnter", "InsertEnter" }, {
      group = group,
      callback = vim.schedule_wrap(function(event) bind_escape(event.buf) end),
    })
  end
  vim.api.nvim_create_autocmd("BufEnter", {
    group = group,
    callback = function(event) M.refresh_debug(event.buf) end,
  })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    callback = function(event)
      replace("filetype", event.buf, M.filetypes[vim.bo[event.buf].filetype] or {})
      M.lsp(event.buf)
      M.refresh_debug()
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(event.buf) then
          M.apply(M.navigation, event.buf)
        end
      end)
    end,
  })
  vim.api.nvim_create_autocmd("LspAttach", {
    group = group,
    callback = function(event)
      M.lsp(event.buf)
    end,
  })
  vim.api.nvim_create_autocmd("LspDetach", {
    group = group,
    callback = function(event)
      M.lsp(event.buf, event.data.client_id)
    end,
  })
  vim.api.nvim_create_autocmd("BufWipeout", {
    group = group,
    callback = function(event)
      owned[event.buf] = nil
    end,
  })
end

-- Audit definitions before Neovim collapses duplicate mappings to the last one.
-- Plugin-native defaults are inspected through the effective keybinding picker.
function M.audit()
  local global = {}
  for _, section in ipairs({
    "global",
    "navigation",
    "diagnostics",
    "telescope",
    "docpair",
    "surround",
    "trouble",
    "maximizer",
    "lazygit",
    "wiki_index",
    "todo",
    "substitute",
  }) do
    vim.list_extend(global, M[section])
  end
  local issues = {}
  local function inspect(entries, context)
    local mappings = {}
    for _, entry in ipairs(entries) do
      for _, mode in ipairs(type(entry.mode) == "table" and entry.mode or { entry.mode or "n" }) do
        local lhs =
          vim.api.nvim_replace_termcodes(entry[1]:gsub("<leader>", vim.g.mapleader), true, true, true)
        for _, previous in ipairs(mappings) do
          if mode == previous.mode then
            local same = lhs == previous.lhs
            if same or lhs:sub(1, #previous.lhs) == previous.lhs or previous.lhs:sub(1, #lhs) == lhs then
              issues[#issues + 1] = {
                kind = same and "duplicate" or "prefix",
                context = context,
                mode = mode,
                lhs = entry[1],
                other = previous.label,
              }
            end
          end
        end
        mappings[#mappings + 1] = { mode = mode, lhs = lhs, label = entry[1] }
      end
    end
  end
  inspect(global, "global")
  for filetype, entries in pairs(M.filetypes) do
    -- The original wiki has two intentional local overrides. All other
    -- duplicate or prefix definitions remain errors, including within wiki.
    local inherited = vim.tbl_filter(function(entry)
      return not (M.context_overrides[filetype] or {})[entry[1]]
    end, global)
    local combined = vim.list_extend(inherited, entries)
    if filetype == "c" or filetype == "cpp" or filetype == "zig" then
      vim.list_extend(combined, M.debug)
    end
    inspect(combined, filetype)
  end
  return issues
end
return M
