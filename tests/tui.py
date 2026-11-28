#!/usr/bin/env python3
"""Real terminal key regression for the original Docpair/Which-Key problem."""
import argparse, json, os, subprocess, tempfile, time, traceback, re
from pathlib import Path
import pexpect

p = argparse.ArgumentParser()
p.add_argument("--nvim", required=True)
p.add_argument("--clangd", required=True)
p.add_argument("--report", required=True)
a = p.parse_args()
root = Path(__file__).resolve().parents[1]
report = {"passed": False, "checks": []}
with tempfile.TemporaryDirectory(prefix="phonon-tui-") as tmp:
    t = Path(tmp)
    (t / "config").mkdir()
    (t / "config/nvim").symlink_to(root)
    project = t / "project"
    subprocess.run(["git", "init", "-q", str(project)], check=True)
    (project / "first.c").write_text(
        "/// Documentation for first.\nint first(void) { return 1; }\n"
    )
    (project / "second.java").write_text("class Second {}\n")
    env = os.environ.copy()
    env.update(
        {
            f"XDG_{n}_HOME": str(t / n.lower())
            for n in ["CONFIG", "DATA", "STATE", "CACHE"]
        }
    )
    env["PATH"] = str(Path(a.clangd).resolve().parent) + os.pathsep + env["PATH"]
    env["TERM"] = "xterm-256color"
    env.pop("TMUX", None)
    child = pexpect.spawn(
        str(Path(a.nvim).resolve()),
        [
            "-i",
            "NONE",
            "-n",
            "--cmd",
            "luafile " + str(root / "tests/bootstrap.lua"),
            "first.c",
        ],
        cwd=str(project),
        env=env,
        dimensions=(48, 160),
        encoding="utf-8",
        timeout=15,
    )

    # Drain terminal output during pauses so the editor cannot block on a full PTY.
    terminal_pending = ""

    def settle(seconds=0.25):
        global terminal_pending
        end = time.monotonic() + seconds
        while time.monotonic() < end:
            try:
                # This PTY has no real terminal emulator. Answer color queries
                # as an xterm would, rather than suppress Neovim's DSR warning.
                chunk = child.read_nonblocking(65536, timeout=0.03)
                with (t / "terminal.log").open("a") as log:
                    log.write(repr(chunk) + "\n")
                terminal_pending += chunk
                for code, color in [("11", "1818/1818/1818"), ("10", "eeee/eeee/eeee")]:
                    for ending in ["\x07", "\x1b\\"]:
                        query = "\x1b]" + code + ";?" + ending
                        while query in terminal_pending:
                            child.send("\x1b]" + code + ";rgb:" + color + "\x07")
                            terminal_pending = terminal_pending.replace(query, "", 1)
                # The status reply marks completion of the preceding OSC query.
                while "\x1b[5n" in terminal_pending:
                    child.send("\x1b[0n")
                    terminal_pending = terminal_pending.replace("\x1b[5n", "", 1)
                terminal_pending = terminal_pending[-100:]
            except pexpect.TIMEOUT:
                pass

    def send(keys, delay=0.25):
        child.send(keys)
        settle(delay)

    def state():
        file = t / "state.json"
        file.unlink(missing_ok=True)
        code = (
            "local p=require('docpair').inspect();vim.fn.writefile({vim.json.encode({pairs=p,win=vim.api.nvim_get_current_win(),qmap=vim.fn.maparg('q','n'),mode=vim.fn.mode(),errmsg=vim.v.errmsg,history=vim.api.nvim_exec2('messages',{output=true}).output,modified=vim.bo.modified,buf=vim.api.nvim_get_current_buf(),ft=vim.bo.filetype,name=vim.api.nvim_buf_get_name(0),floats=vim.tbl_filter(function(w)return vim.api.nvim_win_get_config(w).relative~='' end,vim.api.nvim_list_wins()),kc=vim.fn.maparg('<leader>Kc','n'),messages=test_messages})},"
            + json.dumps(str(file))
            + ")"
        )
        send(":lua " + code + "\r")
        end = time.monotonic() + 4
        while not file.exists() and time.monotonic() < end:
            settle(0.1)
        assert file.exists(), "Terminal command did not execute"
        result = json.loads(file.read_text())
        assert "stack traceback" not in result["errmsg"], result["errmsg"]
        assert not re.search(
            r"E\d+:|Error executing|Error detected|stack traceback", result["history"]
        ), result["history"]
        assert not [m for m in result["messages"] if m["level"] >= 3], result[
            "messages"
        ]
        return result

    try:
        settle(2)
        send("\x1b")
        before = state()
        assert before["ft"] == "c" and before["kc"]
        send(" pp")
        s = state()
        assert len(s["pairs"]) == 1
        pair = s["pairs"][0]
        assert s["win"] == pair["source_window"]
        for expected in ["markdown", "raw", "notes", "text"]:
            send(" ", 0.75)
            send("p", 0.75)
            send("m")
            assert state()["pairs"][0]["view"] == expected
        report["checks"].append(
            "Actual Space/p/m with 750 ms pauses works on first source entry"
        )
        send("\x0c")
        s = state()
        assert s["win"] == pair["notes_window"]
        send(" ", 0.75)
        send("p", 0.75)
        send("m")
        assert state()["pairs"][0]["view"] == "markdown"
        send("\x08")
        assert state()["win"] == pair["source_window"]
        report["checks"].append(
            "Ctrl-L/Ctrl-H and paused leader work in both Docpair windows"
        )
        send(" pq")
        s = state()
        assert not s["pairs"], s
        send(":edit second.java\r")
        s = state()
        assert s["ft"] == "java" and not s["kc"], s
        send(":buffer first.c\r")
        s = state()
        assert s["kc"], s
        send(" pp")
        s = state()
        order = ["text", "markdown", "raw", "notes"]
        expected = order[(order.index(s["pairs"][0]["view"]) + 1) % 4]
        send(" ", 0.75)
        send("p", 0.75)
        send("m")
        s = state()
        assert s["pairs"][0]["view"] == expected, s
        report["checks"].append(
            "C/Java buffer switches and repeated Docpair opening preserve context and triggers"
        )
        # Open help while the Docpair source is still visible. DocumentedClose
        # closes both paired windows by design, so it is not a source return.
        send("\x1bOP")
        s = state()
        assert s["ft"] == "help" and s["name"].endswith("phonon.txt"), s
        send("q")
        s = state()
        assert s["ft"] == "c", s
        report["checks"].append(
            "Literal terminal F1 opens the guide from Docpair and q returns to its source"
        )
        send("2G0wK", 0.8)
        s = state()
        assert s["floats"], s
        send("K")
        s = state()
        assert s["win"] in s["floats"], s
        send("q")
        s = state()
        assert s["ft"] == "c", s
        report["checks"].append(
            "Literal K opens real clangd documentation, focuses it on repeat and closes with q"
        )
        report["passed"] = True
    except Exception as error:
        report["error"] = traceback.format_exc()
        Path(a.report + ".terminal.log").write_bytes((t / "terminal.log").read_bytes())
    finally:
        child.send("\x1b:qa!\r")
        try:
            child.expect(pexpect.EOF, timeout=4)
        except pexpect.TIMEOUT:
            child.terminate(force=True)
Path(a.report).write_text(json.dumps(report, indent=2))
print(json.dumps(report, indent=2))
raise SystemExit(not report["passed"])
