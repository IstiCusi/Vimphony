#!/usr/bin/env python3
"""Use a real Python interpreter; never execute source buffer statements."""
import json, subprocess, sys, tempfile
from pathlib import Path

script = Path(__file__).resolve().parents[1] / "scripts/python-help.py"


def resolve(source, symbol):
    p = subprocess.run(
        [sys.executable, str(script)],
        input=json.dumps({"source": source, "symbol": symbol}),
        text=True,
        capture_output=True,
        check=True,
    )
    return json.loads(p.stdout)


checks = [
    ("", "len", "number of items"),
    ("import math as m", "m.sqrt", "square root"),
    ("from math import sin as wave", "wave", "sine"),
    ("from math import (\n cos as wave,\n sin,\n)", "wave", "cosine"),
    (
        'def custom(value):\n    """Local documentation."""\n    return value',
        "custom",
        "Local documentation.",
    ),
    (
        'class Widget:\n    def action(self):\n        """Method documentation."""\n        pass',
        "Widget.action",
        "Method documentation.",
    ),
    ("def unfinished(", "len", "number of items"),
]
for source, symbol, needle in checks:
    result = resolve(source, symbol)
    assert needle.lower() in "\n".join(result.get("lines", [])).lower(), result
with tempfile.TemporaryDirectory() as tmp:
    marker = Path(tmp) / "must-not-exist"
    source = "import os; os.open(" + repr(str(marker)) + ", os.O_CREAT)\nlen([])"
    result = resolve(source, "len")
    assert result.get("lines") and not marker.exists(), result
    # An unrelated import must not block a valid builtin lookup.
    result = resolve("import missing_package_87234234\nlen([])", "len")
    assert result.get("lines"), result
assert "error" in resolve("from .module import thing", "thing")
assert "error" in resolve("", "no_such_symbol_928239")
print(
    "PASS 11 Python documentation cases: builtins, aliases, multiline imports, source/method docstrings, incomplete source, no buffer-code execution, unrelated imports and missing symbols"
)
