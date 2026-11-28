#!/usr/bin/env python3
"""Resolve pydoc through import ASTs without executing editor-buffer statements."""
import ast
import builtins
import contextlib
import importlib
import io
import json
import pydoc
import sys


def lookup(request):
    symbol = request["symbol"]
    parts = symbol.split(".")
    if not all(part.isidentifier() for part in parts):
        return {"error": "No Python identifier under the cursor"}
    try:
        tree = ast.parse(request.get("source", ""))
    except SyntaxError:
        tree = ast.Module(body=[], type_ignores=[])
    head = parts[0]
    # Local definitions can be documented directly, without importing this file.
    nodes = tree.body
    definition = None
    for part in parts:
        definition = next(
            (
                n
                for n in nodes
                if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef))
                and n.name == part
            ),
            None,
        )
        if definition is None:
            break
        nodes = definition.body
    if definition is not None:
        doc = ast.get_docstring(definition) or "No docstring is defined."
        signature = symbol
        if hasattr(definition, "args") and hasattr(ast, "unparse"):
            signature += "(" + ast.unparse(definition.args) + ")"
        return {
            "lines": [signature, "", *doc.splitlines()],
            "provider": "source docstring",
        }
    imports = sorted(
        (
            n
            for n in ast.walk(tree)
            if isinstance(n, (ast.Import, ast.ImportFrom))
            and n.lineno <= request.get("line", 10**9)
        ),
        key=lambda n: n.lineno,
        reverse=True,
    )
    target = None
    for node in imports:
        for alias in node.names:
            bound = alias.asname or (
                alias.name.split(".")[0] if isinstance(node, ast.Import) else alias.name
            )
            if bound != head:
                continue
            if isinstance(node, ast.Import):
                module = importlib.import_module(alias.name)
                target = module if alias.asname else importlib.import_module(head)
            else:
                if node.level:
                    return {
                        "error": "Relative imports need project context; use LSP documentation for this symbol"
                    }
                target = getattr(importlib.import_module(node.module), alias.name)
            break
        if target is not None:
            break
    if target is None:
        target = getattr(builtins, head, None)
    if target is None and head in getattr(sys, "stdlib_module_names", ()):
        target = importlib.import_module(head)
    if target is None:
        return {
            "error": "No local documentation for '"
            + symbol
            + "'; use its language server for inferred values"
        }
    for part in parts[1:]:
        target = getattr(target, part)
    return {
        "lines": pydoc.render_doc(target, renderer=pydoc.plaintext).splitlines(),
        "provider": "pydoc",
    }


def main():
    try:
        request = json.load(sys.stdin)
        # Imported libraries may print on import. Keep the protocol JSON intact.
        with contextlib.redirect_stdout(io.StringIO()):
            result = lookup(request)
    except Exception as error:
        result = {"error": str(error)}
    print(json.dumps(result))


if __name__ == "__main__":
    main()
