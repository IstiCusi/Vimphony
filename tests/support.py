"""Isolated full-configuration editor used by the regression suites."""

import os, subprocess, tempfile, re
from pathlib import Path
import pynvim

ROOT = Path(__file__).resolve().parents[1]


class Editor:
    def __init__(self, nvim, clangd, report, filetype="c", scratch=False):
        self.report = report
        self.temp = tempfile.TemporaryDirectory(prefix="phonon-config-test-")
        self.path = Path(self.temp.name)
        (self.path / "config").mkdir()
        (self.path / "config/nvim").symlink_to(ROOT, target_is_directory=True)
        subprocess.run(["git", "init", "-q", str(self.path / "project")], check=True)
        self.project = self.path / "project"
        self.source = self.project / ("first." + filetype)
        self.source.write_text(
            "/// First documentation\nint first(void) { return 1; }\n"
            if filetype == "c"
            else "class Demo {}\n"
        )
        env = os.environ.copy()
        for name in ["CONFIG", "DATA", "STATE", "CACHE"]:
            env["XDG_" + name + "_HOME"] = str(self.path / name.lower())
        env["PATH"] = str(Path(clangd).resolve().parent) + os.pathsep + env["PATH"]
        env["TERM"] = "xterm-256color"
        env.pop("TMUX", None)
        cmd = [
            "env",
            *[k + "=" + v for k, v in env.items()],
            str(Path(nvim).resolve()),
            "--embed",
            "--headless",
            "-i",
            "NONE",
            "-n",
            "--cmd",
            "luafile " + str(ROOT / "tests/bootstrap.lua"),
        ]
        if not scratch:
            cmd.append(str(self.source))
        self.n = pynvim.attach("child", argv=cmd)
        self.n.ui_attach(180, 55, rgb=True)
        self.settle(1000)
        self.n.command("cd " + str(self.project))

    def lua(self, code, *params):
        return self.n.exec_lua(code, *params)

    def settle(self, ms=120):
        self.n.exec_lua("vim.wait(...); vim.cmd.redraw()", ms)

    def keys(self, value, ms=150):
        self.n.input(value)
        self.settle(ms)

    def cmd(self, value):
        self.n.command(value)
        self.settle()

    def map(self, key, mode="n"):
        return self.n.funcs.maparg(key, mode, False, True)

    def edit(self, path, content=None):
        path = Path(path)
        if content is not None:
            path.write_text(content)
        self.n.api.cmd({"cmd": "edit", "bang": True, "args": [str(path)]}, {})
        self.settle(250)

    def close(self):
        history = self.lua(
            'return vim.api.nvim_exec2("messages", {output=true}).output'
        )
        error = self.lua("return vim.v.errmsg")
        # Runtime ftplugins use silent! probes which may set v:errmsg without
        # emitting an error. Check actual message history and Lua tracebacks.
        if re.search(r"E\d+:|Error executing|Error detected|stack traceback", history):
            self.report.setdefault("editor_errors", []).append(history)
        if "stack traceback" in error:
            self.report.setdefault("editor_errors", []).append(error)
        self.report["messages"] += self.lua("return test_messages")
        self.report["overrides"] += self.lua("return test_overrides")
        self.report.setdefault("deprecations", []).extend(
            self.lua("return test_deprecations")
        )
        try:
            self.n.command("qa!")
        except EOFError:
            pass
        self.n.close()
        self.temp.cleanup()
