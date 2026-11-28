#!/usr/bin/env python3
"""Contextual documentation, real Python help, UI navigation and print pipeline."""
import argparse, json, os, sys, traceback
from pathlib import Path
from support import Editor

p = argparse.ArgumentParser()
p.add_argument("--nvim", required=True)
p.add_argument("--clangd", required=True)
p.add_argument("--report", required=True)
a = p.parse_args()
root = Path(__file__).resolve().parents[1]
report = {"passed": False, "steps": [], "messages": [], "overrides": []}
e = None


def step(text):
    report["steps"].append(text)
    print("PASS", text, flush=True)


def floats():
    return e.lua(
        'local r={};for _,w in ipairs(vim.api.nvim_list_wins()) do if vim.api.nvim_win_get_config(w).relative~="" then r[#r+1]={win=w,lines=vim.api.nvim_buf_get_lines(vim.api.nvim_win_get_buf(w),0,-1,false)} end end;return r'
    )


def close_floats():
    e.lua(
        'for _,w in ipairs(vim.api.nvim_list_wins()) do if vim.api.nvim_win_get_config(w).relative~="" then vim.api.nvim_win_close(w,true) end end'
    )
    e.settle()


def has_doc(text):
    return any(text.lower() in "\n".join(f["lines"]).lower() for f in floats())


def start_fixture():
    client = e.lua(
        'return vim.lsp.start({name="help-fixture",cmd={...},root_dir=vim.fn.getcwd()})',
        sys.executable,
        str(root / "tests/lsp_fixture.py"),
    )
    assert e.lua(
        "local id=...;return vim.wait(5000,function()local c=vim.lsp.get_client_by_id(id);return c and c.initialized end)",
        client,
    )
    return client


try:
    e = Editor(a.nvim, a.clangd, report, "java")
    report["nvim"] = e.lua("return tostring(vim.version())")
    source = e.n.current.buffer.number
    for keys in ["<F1>", "i<F1>", "v<F1>"]:
        e.keys(keys)
        assert e.n.current.buffer.options["filetype"] == "help"
        assert e.n.current.buffer.name.endswith(
            "/doc/phonon.txt"
        ), e.n.current.buffer.name
        assert e.lua("return vim.fn.mode()") == "n"
        e.keys("q")
        assert e.n.current.buffer.number == source
    step(
        "F1 opens the configuration guide from Normal, Insert and Visual mode; q returns to source"
    )
    e.keys("<S-F1>")
    assert e.n.current.buffer.options[
        "filetype"
    ] == "help" and e.n.current.buffer.name.endswith("help.txt")
    e.keys("q")
    step("Shift-F1 preserves access to Neovim help")
    client = start_fixture()
    e.keys("K", 500)
    assert has_doc("Fixture symbol"), floats()
    e.keys("K")
    assert e.n.api.win_get_config(0)["relative"] != ""
    e.keys("q")
    assert e.n.current.buffer.number == source
    e.lua("vim.lsp.get_client_by_id(...):stop(true)", client)
    e.settle(250)
    e.keys("K")
    assert not floats() and e.map("K")["desc"] == "Show context information"
    step(
        "K uses LSP hover, repeated K focuses the preview, and detach keeps the context binding"
    )

    e.edit(e.project / "manual.py", "import math as m\nm.sqrt(9)\n")
    pybuf = e.n.current.buffer.number
    e.n.current.window.cursor = (2, 3)
    assert e.map(" k") and e.map(" fm")
    e.keys("K", 1200)
    assert has_doc("square root"), floats()
    e.keys("K")
    assert e.n.api.win_get_config(0)["relative"] != ""
    e.keys("q")
    assert e.n.current.buffer.number == pybuf
    step(
        "Python K resolves an imported alias with real pydoc and supports preview focus/close"
    )
    client = start_fixture()
    e.keys("K", 500)
    assert has_doc("Fixture symbol")
    close_floats()
    e.keys(" fm", 1200)
    assert has_doc("square root")
    close_floats()
    e.lua("vim.lsp.get_client_by_id(...):stop(true)", client)
    e.settle()
    step(
        "Python K prefers LSP while Space fm explicitly opens Python manual documentation"
    )
    venv = e.project / "venv"
    (venv / "bin").mkdir(parents=True)
    marker = e.project / "python-used.txt"
    wrapper = venv / "bin/python"
    wrapper.write_text(
        "#!"
        + sys.executable
        + "\nimport os,sys\nopen("
        + repr(str(marker))
        + ',"w").write("called")\nos.execv('
        + repr(sys.executable)
        + ",["
        + repr(sys.executable)
        + "]+sys.argv[1:])\n"
    )
    wrapper.chmod(0o755)
    e.lua("vim.env.VIRTUAL_ENV=...", str(venv))
    e.keys(" fm", 1200)
    assert marker.exists() and has_doc("square root")
    close_floats()
    e.lua("vim.env.VIRTUAL_ENV=nil")
    step("Python manual lookup uses the selected virtual-environment interpreter")
    # Simulate a slow subprocess and change buffers before the result arrives.
    e.lua(
        """_G.saved_system=vim.system;vim.system=function(_,_,cb) _G.late_doc=cb;return {kill=function()end} end;require('config.help').python();vim.system=saved_system"""
    )
    e.edit(e.project / "other.java", "class Other {}\n")
    e.lua(
        'late_doc({code=0,stdout=vim.json.encode({lines={"STALE DOC"}})});late_doc=nil;saved_system=nil'
    )
    e.settle()
    assert not has_doc("STALE DOC") and not e.map(" fm")
    step("A late documentation response cannot reopen a preview after changing buffers")

    e.edit(e.project / "manual.c", "int clock_gettime(void);\n")
    e.n.current.window.cursor = (1, 5)
    result = e.lua(
        """local system,executable,man=vim.system,vim.fn.executable,rawget(vim.cmd,'Man');local calls,opened={},nil
vim.fn.executable=function(x)if x=='man' then return 1 end return executable(x) end
vim.system=function(argv,opts,cb) if argv[1]~='man' then return system(argv,opts,cb) end;calls[#calls+1]=argv;cb({code=argv[3]=='3' and 0 or 1,stdout=argv[3]=='3' and '/manual/clock_gettime.3' or ''});return {kill=function()end} end
rawset(vim.cmd,'Man',function(opts)opened=opts.args end)
local ok,err=pcall(function() require('config.help').manual();assert(vim.wait(2000,function()return opened~=nil end)) end)
vim.system,vim.fn.executable=system,executable;rawset(vim.cmd,'Man',man);assert(ok,err);return {calls=calls,opened=opened}"""
    )
    assert [c[2] for c in result["calls"]] == ["2", "3"] and result["opened"] == [
        "3",
        "clock_gettime",
    ], result
    report["overrides"].append(
        "Manual subprocess/page opening simulated; system man is unavailable on test host"
    )
    step(
        "C manual lookup checks original section 2 then section 3 before opening the matching page"
    )
    e.edit(e.project / "demo_k.asm", "LDA #$01\n")
    assert e.n.current.buffer.options["filetype"] == "kickass"
    assert e.map(" ka") and e.map(" fm")
    result = e.lua(
        """local system,executable,man=vim.system,vim.fn.executable,rawget(vim.cmd,'Man');local opened
vim.fn.executable=function(x)if x=='man' then return 1 end return executable(x) end
vim.system=function(argv,opts,cb) if argv[1]~='man' then return system(argv,opts,cb) end;assert(argv[3]=='99' and argv[4]=='lda');cb({code=0,stdout='/manual/lda.99'});return {kill=function()end} end
rawset(vim.cmd,'Man',function(opts)opened=opts.args end)
local ok,err=pcall(function()require('config.help').symbol();assert(vim.wait(2000,function()return opened~=nil end))end)
vim.system,vim.fn.executable=system,executable;rawset(vim.cmd,'Man',man);assert(ok,err);return opened"""
    )
    assert result == ["99", "lda"]
    e.n.current.buffer.options["filetype"] = "java"
    e.settle()
    assert not e.map(" ka") and not e.map(" fm")
    step(
        "KickAssembler K selects lowercase 6502 section 99; its keys disappear on a filetype change"
    )

    e.edit(e.project / "other.java")
    e.keys(" ee")
    assert e.n.current.buffer.options["filetype"] == "NvimTree"
    assert (
        e.map("K")["desc"] == "Show selected file information"
        and e.map("gK")
        and e.map("gJ")
    )
    e.keys("<F1>")
    assert any(
        "Close" in line or "close" in line for line in e.n.current.buffer[:]
    ), e.n.current.buffer[:]
    e.keys("<F1>")
    e.keys("jK")
    assert floats()
    close_floats()
    e.keys(" ?")
    assert e.n.current.buffer.options["filetype"] == "TelescopePrompt"
    results = e.lua(
        'local r={};for entry in require("telescope.actions.state").get_current_picker(vim.api.nvim_get_current_buf()).manager:iter() do local v=entry.value;r[#r+1]={lhs=v.lhs,mode=v.mode,desc=v.desc or ""} end;return r'
    )
    assert (
        len([r for r in results if r["lhs"] == "K" and r["mode"] == "n"]) == 1
    ), results
    e.keys("<Esc><Esc>")
    e.keys(" ee")
    step(
        "Nvim-tree F1/K provide help/file information; key search hides overridden global mappings"
    )
    e.keys("-")
    assert e.n.current.buffer.options["filetype"] == "oil"
    assert e.map("K")["desc"] == "Preview selected file"
    e.keys("<F1>")
    assert floats()
    close_floats()
    e.edit(e.project / "other.java")
    step("Oil F1 opens directory help and K is assigned to file preview")
    e.keys(" ff")
    assert e.n.current.buffer.options["filetype"] == "TelescopePrompt"
    count = len(floats())
    e.keys("<F1>")
    assert len(floats()) > count
    e.keys("<Esc>")
    e.keys("<Esc><Esc>")
    e.edit(e.project / "other.java")
    step("Telescope F1 shows the picker controls")

    e.edit(e.project / "print.c", "int example(void) { return 0; }\n")
    (e.project / "output.tex").write_text("project sentinel")
    modified = e.n.current.buffer.options["modified"]
    result = e.lua(
        r"""local system,executable=vim.system,vim.fn.executable;local calls,dir={},nil
vim.fn.executable=function(x)if x=='pdflatex' or x=='lpr' then return 1 end return executable(x)end
vim.system=function(argv,opts,cb)
 if argv[1]~='pdflatex' and argv[1]~='lpr' then return system(argv,opts,cb) end
 calls[#calls+1]=argv;dir=opts.cwd
 if argv[1]=='pdflatex' then local tex=table.concat(vim.fn.readfile(dir..'/print.tex'),'\n');assert(tex:find('\\inputminted',1,true));assert(not tex:find('int example',1,true));assert(vim.fn.readfile(dir..'/source.txt')[1]:find('int example',1,true));vim.fn.writefile({'fake PDF'},dir..'/print.pdf') end
 cb({code=0,stdout='',stderr=''});return {kill=function()end}
end
local ok,err=pcall(function()require('modules.print').print_buffer();assert(vim.wait(2000,function()return #calls==2 and vim.fn.isdirectory(dir)==0 end))end)
vim.system,vim.fn.executable=system,executable;assert(ok,err);return {calls=calls,directory=dir}"""
    )
    assert [c[0] for c in result["calls"]] == ["pdflatex", "lpr"] and not Path(
        result["directory"]
    ).exists()
    assert (
        e.project / "output.tex"
    ).read_text() == "project sentinel" and e.n.current.buffer.options[
        "modified"
    ] == modified
    report["overrides"].append(
        "Print subprocesses simulated; no job sent to a real printer"
    )
    step(
        "Printing uses a temporary source snapshot, preserves project files and cleans up after spooling"
    )
    # The status indicator can lag behind the real plugin state.
    result = e.lua(
        """local saved={};for _,n in ipairs({'copilot.command','copilot.client','copilot_cmp'}) do saved[n]=package.loaded[n] end
local flag=vim.g.copilot_enabled;local disabled=false;local calls={}
package.loaded['copilot.command']={enable=function()disabled=false;calls[#calls+1]='enable' end,disable=function()disabled=true;calls[#calls+1]='disable'end}
package.loaded['copilot.client']={is_disabled=function()return disabled end};package.loaded.copilot_cmp={}
vim.g.copilot_enabled=false;require('config.actions').toggle_copilot()
vim.g.copilot_enabled=true;require('config.actions').toggle_copilot()
vim.g.copilot_enabled=false;require('config.actions').toggle_copilot()
for _,n in ipairs({'copilot.command','copilot.client','copilot_cmp'})do package.loaded[n]=saved[n]end;vim.g.copilot_enabled=flag;return calls"""
    )
    assert result == ["disable", "enable", "disable"], result
    report["overrides"].append(
        "Copilot command/client interfaces simulated; no account or remote service used"
    )
    step(
        "Copilot toggle follows actual enable state even when status information is stale"
    )
    for name, value in [("project-a", 1), ("project-b", 2)]:
        folder = e.project / name / ".nvim"
        folder.mkdir(parents=True)
        (folder / "settings.json").write_text(json.dumps({"value": value}))
    result = e.lua(
        """local a,b,plain=...;local m=require('config.rootmeta');m.find_root(a);m.load();assert(m.get('settings','value')==1);m.find_root(b);assert(m.get('settings')==nil);m.load();assert(m.get('settings','value')==2);m.find_root(plain);return m.root==nil and m.get('settings')==nil""",
        str(e.project / "project-a"),
        str(e.project / "project-b"),
        str(e.project),
    )
    assert result
    step(
        "Project metadata is cleared when selecting a different root or leaving a project"
    )
    e.close()
    e = None
    assert not report.get("deprecations"), report.get("deprecations")
    assert not report.get("editor_errors"), report.get("editor_errors")
    assert not [
        m
        for m in report["messages"]
        if m["level"] >= 3 or "deprecated" in m["message"].lower()
    ], report["messages"]
    step("No warnings, errors or deprecated API calls in documentation workflows")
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
    Path(a.report).write_text(json.dumps(report, indent=2))
sys.exit(not report["passed"])
