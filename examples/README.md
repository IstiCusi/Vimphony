# Quick local walkthrough

Open `docpair-demo.c`: Space pp opens its documentation, Space pm changes the view, Ctrl+l/h changes windows, Space pq closes the pair. Pause after Space and after p to exercise the leader menu.

On the include line, `gf` opens the local header. Opening `context-demo.java` should remove the Clective keys from that buffer; returning to C should restore them. General symbol keys Space co/cw depend on the corresponding language server actually attaching.

Open `tasks.norg` and try Space otd/otu on a task. Return to C: these Neorg edit keys should be absent. This example requires installed Neorg parsers.

SDK integration is tested with a generated temporary SDK in `tests/run.py`, so it never rewrites the real Amiga/C64 profiles.

## Help and manuals

Open `help-demo.py` and put the cursor on `sqrt`, `wave` or `square`.

- **K** requests LSP information when available, otherwise Python documentation.
- **Space fm** explicitly opens local Python documentation, including the local `square` docstring. Repeat to focus the preview, then **q** to close it.
- **F1** opens the configuration guide. **q** returns to the previous window.
- **Shift+F1** opens Neovim help. **Space ?** searches effective keys.
- In Nvim-tree/Oil, **F1** explains the interface and **K** shows information/a preview of the selected file.

Do the same F1/q sequence while Docpair is open: it should return to the source pane. `Space pq` is separate: Docpair closes **both** paired windows; if they were the last editing windows, the plugin leaves an empty buffer. This is the existing plugin behavior. Use buffer navigation to return to a file.
