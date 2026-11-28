#!/usr/bin/env python3
"""Full configuration regression tests. Requires installed locked plugins and pynvim.
Downloads are disabled; no host SDK installation or user session is changed.
"""
import argparse, json, os, subprocess, sys, tempfile, traceback
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--nvim", required=True)
parser.add_argument("--clangd", required=True)
parser.add_argument("--report", required=True)
args = parser.parse_args()
report = {"passed": False, "steps": [], "overrides": [], "messages": []}

from functools import partial
from support import Editor as ConfigEditor

Editor = partial(ConfigEditor, args.nvim, args.clangd, report)


def step(name):
    report["steps"].append(name)
    print("PASS", name, flush=True)


e = None
try:
    e = Editor("java")
    expected_docpair = Path(os.environ.get("DOCPAIR_DEV_DIR", ROOT / "installations/plugins/docpair.nvim")).resolve()
    assert e.lua('return vim.uv.fs_realpath(require("lazy.core.config").plugins["docpair.nvim"].dir)') == str(expected_docpair)
    report["nvim"] = e.lua("return tostring(vim.version())")
    assert not e.lua("return package.loaded.clective ~= nil")
    assert not e.map(" Kc") and not e.map(" otd")
    assert e.map(" ff") and e.map(" wr")
    assert not e.lua("return package.loaded.copilot ~= nil")
    assert e.n.funcs.exists(":OpenAnyZigDirectory") == 2
    step(
        "Java-only startup does not load Clective or Copilot or expose Neorg edit keys"
    )
    fixture = e.lua(
        'return vim.lsp.start({name="mapping-fixture",cmd={...},root_dir=vim.fn.getcwd()})',
        sys.executable,
        str(ROOT / "tests/lsp_fixture.py"),
    )
    assert e.lua(
        "local id=...;return vim.wait(5000,function() local c=vim.lsp.get_client_by_id(id);return c and c.initialized end)",
        fixture,
    )
    e.settle()
    assert e.map(" co") and e.map(" cw") and e.map(" rn")
    assert not e.map("gi") and not e.map(" ca")
    step("LSP keys follow actual capabilities in Java, not Clective filetypes")
    second = e.lua(
        'return vim.lsp.start({name="second-fixture",cmd={...},root_dir=vim.fn.getcwd()})',
        sys.executable,
        str(ROOT / "tests/lsp_fixture.py"),
    )
    assert e.lua(
        "local id=...;return vim.wait(5000,function() local c=vim.lsp.get_client_by_id(id);return c and c.initialized end)",
        second,
    )
    e.lua("vim.lsp.get_client_by_id(...):stop(true)", fixture)
    e.settle(300)
    assert e.map(" co") and e.map(" rn")
    e.lua("vim.lsp.get_client_by_id(...):stop(true)", second)
    e.settle(300)
    assert not e.map(" co") and not e.map(" rn")
    step(
        "LSP detach keeps capabilities provided by another client and removes only owned keys"
    )
    e.close()
    e = None

    e = Editor()
    assert e.lua(
        'return vim.wait(7000,function()local c=vim.lsp.get_clients({bufnr=0,name="clangd"})[1];return c and c.initialized end)'
    )
    assert e.lua('return #vim.lsp.get_clients({bufnr=0,name="clangd"})') == 1
    assert e.map(" Kc") and e.map(" fi") and e.map(" co")
    step(
        "C startup attaches one real clangd and enables Clective plus general symbol keys"
    )
    profiles = e.lua('return require("clective").options().profiles')
    for name in ["amiga-c", "NDK3.5-c", "c64", "native-c", "native-cpp"]:
        assert name in profiles
    assert profiles["amiga-c"]["include_dirs"] == [
        "~/Development/codesnips/amiga/include"
    ]
    step("Personal SDK profiles and paths are preserved")
    assert e.map(" sc")["desc"] == "Change surrounding pair"
    e.n.api.buf_set_lines(0, 0, -1, False, ["alpha"])
    e.n.api.win_set_cursor(0, [1, 0])
    e.keys(" sl)")
    assert e.n.current.line == "(alpha)", e.n.current.line
    e.keys(" sc)]")
    assert e.n.current.line == "[alpha]", e.n.current.line
    step("Surround current line and change pair work on distinct real key sequences")
    e.keys("u")
    e.cmd("write")
    e.edit(e.project / "second.java", "class Second {}\n")
    assert not e.map(" Kc") and not e.map(" fi") and not e.map(" otd")
    e.edit(e.source)
    assert e.map(" Kc")
    # Clective intentionally resolves .c by its extension. Exercise an explicit
    # filetype change on a neutral extension instead of contradicting that rule.
    e.edit(e.project / "neutral.txt", "plain text\n")
    e.n.current.buffer.options["filetype"] = "python"
    e.settle()
    assert e.map(" nv")
    e.n.current.buffer.options["filetype"] = "java"
    e.settle()
    assert not e.map(" Kc") and not e.map(" nv")
    e.edit(e.source)
    assert e.map(" Kc")
    step("C/Java buffer and filetype changes do not leak language-specific keys")

    e.n.api.buf_set_lines(
        0, 0, -1, False, ["/// First documentation", "int first(void) { return 1; }"]
    )
    e.cmd("write")
    e.keys(" pp")
    pairs = e.lua('return require("docpair").inspect()')
    assert len(pairs) == 1, pairs
    p = pairs[0]
    e.n.api.set_current_win(p["source_window"])
    e.keys(" ", 700)
    e.keys("p", 700)
    e.keys("m")
    assert e.lua('return require("docpair").inspect()[1].view') == "markdown"
    step("Paused leader menu works immediately in Docpair source after LSP attachment")
    e.keys("<C-l>")
    assert e.n.current.window.handle == p["notes_window"]
    for mode in ["raw", "notes", "text", "markdown"]:
        e.keys(" pm")
        assert e.lua('return require("docpair").inspect()[1].view') == mode
    e.keys("<C-h>")
    assert e.n.current.window.handle == p["source_window"]
    e.keys(" pm")
    assert e.lua('return require("docpair").inspect()[1].view') == "raw"
    e.keys(" pq")
    assert not e.lua('return require("docpair").inspect()')
    step("Docpair view cycling, left/right navigation and close work from both panes")

    e.cmd("vsplit")
    right = e.n.current.window.handle
    e.cmd("wincmd h")
    left = e.n.current.window.handle
    e.keys("-")
    e.settle(350)
    assert e.n.current.buffer.options["filetype"] == "oil"
    assert e.map("<C-l>")["rhs"] == "<cmd>TmuxNavigateRight<CR>"
    assert e.map(" er") and e.map(" eh")
    e.keys("<C-l>")
    assert e.n.current.window.handle != left
    e.keys("<C-h>")
    assert e.n.current.window.handle == left
    e.keys(" er")
    assert e.n.current.buffer.options["filetype"] == "oil"
    e.cmd("only!")
    e.edit(e.source)
    step("Oil preserves Ctrl-H/L navigation and exposes contextual refresh/split keys")
    e.keys(" ee")
    e.settle(300)
    assert e.n.current.buffer.options["filetype"] == "NvimTree"
    e.keys("<C-l>")
    assert e.n.current.buffer.options["filetype"] != "NvimTree"
    e.keys(" ee")
    step("Nvim-tree preserves the same window navigation")

    e.keys(" ff", 300)
    assert e.n.current.buffer.options["filetype"] == "TelescopePrompt"
    assert e.map("<C-j>", "i") and e.map("<C-t>", "i")
    e.keys("<Esc><Esc>")
    e.settle()
    assert e.lua('return require("telescope").extensions.zoxide ~= nil')
    step("Telescope custom input keys and zoxide extension coexist")
    e.edit(e.project / "test.wiki", "= Test =\n")
    assert e.n.current.buffer.options["filetype"] == "vimwiki"
    assert (
        "VimwikiRenameFile" in e.map(" wr")["rhs"]
        and "VimwikiDeleteFile" in e.map(" wd")["rhs"]
    )
    assert (
        "VimwikiRenameFile" in e.map(" Wr")["rhs"]
        and "VimwikiDeleteFile" in e.map(" Wd")["rhs"]
    )
    step("Original Vimwiki wr/wd semantics and optional Wr/Wd aliases coexist")
    e.edit(e.project / "sample.py", 'print("hello")\n')
    assert e.map(" fd") and e.map(" nv") and not e.map(" Kc")
    step("Python documentation/environment keys are buffer-local")
    e.edit(e.project / "note.norg", "- ( ) Task\n")
    assert e.map(" otd") and not e.map(" Kc")
    e.keys(" otd")
    assert "(x) Task" in "\n".join(e.n.current.buffer[:]), e.n.current.buffer[:]
    e.edit(e.source)
    assert not e.map(" otd")
    step("Neorg editing keys appear only in Neorg buffers")

    sdk = e.project / "sdk"
    (sdk / "exec").mkdir(parents=True)
    (sdk / "exec/libraries.h").write_text("struct Library { int version; };\n")
    e.lua(
        """local opts=require('clective').options();opts.profiles.test_sdk={label='Test SDK',language='c',build='ignore',system_headers=false,include_dirs={...}};require('clective').setup(opts);require('clective').apply_config('test_sdk')""",
        str(sdk),
    )
    e.n.api.buf_set_lines(0, 0, -1, False, ["#include <exec/l>"])
    e.n.api.win_set_cursor(0, [1, 0])
    e.keys("0f>ii", 700)
    labels = e.lua(
        'return vim.tbl_map(function(x)return x.completion_item.label end,require("cmp").get_entries())'
    )
    assert "exec/libraries.h" in labels, labels
    e.keys("<C-j>")
    # Completion documentation resolves asynchronously; wait for the actual
    # window rather than depending on a fixed 150 ms host scheduling delay.
    assert e.lua('return vim.wait(2000,function() return require("cmp").core.view.docs_view:visible() end)')
    e.keys("<CR>")
    e.keys("<Esc>")
    assert e.n.current.line == "#include <exec/libraries.h>", e.n.current.line
    e.cmd("write")
    source = e.n.current.buffer.number
    e.keys("gf")
    assert e.n.current.buffer.name.endswith("/sdk/exec/libraries.h")
    assert e.lua('return require("clective").context(0).profile') == "test_sdk"
    e.cmd("buffer " + str(source))
    e.keys(" fi", 350)
    assert e.n.current.buffer.options["filetype"] == "TelescopePrompt"
    e.keys("<Esc><Esc>")
    e.settle()
    step("Real SDK include completion, acceptance, gf and header browser work together")
    assert e.lua('return require("clective").status(0)').endswith("Test SDK")
    assert (e.path / "state/nvim/clective/state.json").exists()
    step("Profile status and state persistence remain available")
    linter = e.lua('return require("lint").linters.clangtidy().args')
    assert str(sdk) in linter and "-nostdinc" in linter and "--" in linter, linter
    step("Clang-tidy receives the selected SDK include flags and host-header exclusion")
    e.n.funcs.setreg("+", "clipboard sentinel")
    e.keys(" GG")
    assert e.n.current.buffer[:] == [""]
    assert e.n.funcs.getreg("+") == "clipboard sentinel"
    step("Original Space GG clears the buffer and preserves the clipboard")
    e.n.api.buf_set_lines(0, 0, -1, False, ["persist session"])
    e.cmd("write")
    e.keys(" ws")
    assert list((e.path / "state/nvim/sessions").glob("*"))
    saved_buffer = e.n.current.buffer.name
    e.cmd("enew")
    e.keys(" wr", 400)
    assert e.n.current.buffer.name == saved_buffer
    assert e.n.current.buffer[:] == ["persist session"]
    e.keys(" wd")
    assert not list((e.path / "state/nvim/sessions").glob("*.vim"))
    step(
        "Session save, restore and delete use the current commands and preserve the saved buffer"
    )
    # Check the command-capture action executes exactly once; clipboard backend is
    # represented by a test-local register reader to avoid terminal paste queries.
    e.lua(
        """local old=vim.ui.input;vim.ui.input=function(_,cb)cb('let g:command_count += 1')end;vim.g.command_count=0;require('config.actions').capture_command();vim.ui.input=old"""
    )
    assert e.lua("return vim.g.command_count") == 1
    step("Command output capture executes an Ex command once")
    linked = e.project / "linked file.c"
    linked.write_text("int a;\nint b;\n")
    uri = e.lua("return vim.uri_from_fname(...)", str(linked))
    e.n.api.buf_set_lines(0, 0, -1, False, ["[local code](" + uri + "#L2C3)"])
    e.cmd("write")
    e.n.api.win_set_cursor(0, [1, 3])
    e.keys("gx")
    assert e.n.current.buffer.name == str(linked) and list(
        e.n.current.window.cursor
    ) == [2, 2]
    step("Local Markdown links preserve paths with spaces and line/column anchors")
    e.close()
    e = None

    e = Editor(scratch=True)
    assert e.n.current.buffer.name.endswith("/SCRATCH.md")
    scratch = e.n.current.buffer.number
    e.n.api.buf_set_lines(0, 0, -1, False, ["unsaved scratch"])
    e.cmd("enew")
    assert e.n.api.buf_get_option(scratch, "modified")
    step("Scratch preserves unsaved edits when leaving its buffer")
    e.close()
    e = None
    assert not report.get("deprecations"), report.get("deprecations")
    assert not report.get("editor_errors"), report.get("editor_errors")
    errors = [
        m
        for m in report["messages"]
        if m["level"] >= 3 or "deprecated" in m["message"].lower()
    ]
    assert not errors, errors
    step(
        "No configuration warnings, errors or deprecated API calls in tested workflows"
    )
    report["passed"] = True
except Exception:
    report["error"] = traceback.format_exc()
    print(report["error"], flush=True)
finally:
    if e:
        try:
            e.close()
        except Exception:
            pass
    report["overrides"] = sorted(set(report["overrides"]))
    Path(args.report).parent.mkdir(parents=True, exist_ok=True)
    Path(args.report).write_text(json.dumps(report, indent=2))
sys.exit(not report["passed"])
