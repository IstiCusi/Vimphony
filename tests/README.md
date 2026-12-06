# Regression suite

## FixWhiteSpace and image positions

```bash
nvim --headless -u NONE -l tests/fix_whitespace.lua
```

This focused test needs no installed plugins. It runs the actual command with
native extmarks, virtual lines and a TextChanged observer that calls Neovim's
screenpos, as image.nvim does. It checks anchors including the last buffer line,
UTF-8 and whitespace-only lines, one-step undo/redo, cursor/view, search/registers,
unchanged buffers, disabled undo and unmodifiable buffers. The old whole-buffer
replacement fails with E966; the targeted cleanup preserves the anchors.
This test does not draw graphics through a physical Kitty terminal.

## Full integration suite

Install the plugin revisions from `lazy-lock.json`, plus the norg/norg_meta, Markdown, C, HTML and JavaScript parsers. Treesitter is the Git checkout under installations/plugins/nvim-treesitter at its unmodified official master commit. The tests use the configuration's existing `installations/plugins` directory. Python needs `pynvim` and `pexpect`; put `fd`/`fdfind` in PATH. Supply an actual clangd executable.

```bash
python3 tests/run.py --nvim /path/to/nvim --clangd /path/to/clangd --report /tmp/regression.json
python3 tests/tui.py --nvim /path/to/nvim --clangd /path/to/clangd --report /tmp/terminal.json
python3 tests/help.py --nvim /path/to/nvim --clangd /path/to/clangd --report /tmp/help.json
python3 tests/python_help.py
nvim --headless -u NONE -l tests/keymaps.lua
nvim --headless -u NONE -l tests/treesitter.lua
```

The target version is 0.11.4; 0.12.6 is an additional test version, not an upstream support guarantee. `run.py` attaches a UI to an embedded editor, sends real mapping sequences and uses a real clangd. It also starts a small explicit LSP fixture to test capabilities and multi-client detach independently of a Java toolchain. `tui.py` sends literal terminal input, including Space/p/m with 750 ms pauses, Ctrl+H/L, the F1 terminal sequence and repeated K on real clangd documentation. Its PTY answers terminal color/status queries, as a real terminal would; it does not disable Neovim’s startup warning checks.

`help.py` tests the guide from Normal/Insert/Visual mode, native help, hover attach/detach, real Python/pydoc and venv dispatch, stale async replies, both file browsers, Telescope help and effective mapping search. Manual subprocess/page opening, printer subprocesses and Copilot's command/client interface are explicitly simulated; no real print job or remote Copilot request is made. It also checks that project metadata does not leak between roots. `python_help.py` runs 11 resolver cases, including source text that must never execute. `keymaps.lua` checks a clean map registry and deliberately introduces duplicate/prefix conflicts to verify detection.

The integration suites reject warning/error notifications, deprecated API calls and deprecation notices even when a plugin logs them at INFO level. They also inspect emitted message history and Lua tracebacks in `v:errmsg` to catch scheduled errors which bypass `vim.notify`. Silent runtime probes can leave an ordinary `v:errmsg` value without displaying an error; those are not treated as emitted failures. Expected informational messages remain visible. `treesitter.lua` exercises real Markdown/HTML language injections and the legacy plugin’s node-list query compatibility.

Each run uses isolated state/cache/data directories and a temporary project. Downloads and host tool installation are disabled by `bootstrap.lua`. Missing external linters are listed as exclusions in the JSON output. A memory clipboard replaces OSC52 in these tests. Kitty image rendering and other host-specific language servers are excluded, explicitly recorded rather than treated as verified. These overrides are only in the test harness; the production configuration does not hide their errors.

# Docpair navigation update

For the targeted test of the central key tables and the real Docpair/Oil
integration (without starting unrelated plugins):

```sh
python3 tests/docpair_navigation.py --nvim /path/to/nvim \
  --docpair /path/to/docpair.nvim --oil /path/to/oil.nvim
```

The checked editor versions are 0.11.4 and 0.12.6.

Lazy obtains Docpair from the published IstiCusi/docpair.nvim commit; no plugin checkout is bundled.

## Which-Key presentation regression

```bash
python3 tests/which_key.py --nvim /path/to/nvim --clangd /path/to/clangd --report /tmp/which-key.json
```

This opens the real popup and inspects its rendered text: original group and
action icons, C/C++ versus Java context, LSP icons, delayed leader input in both
Docpair panes and Ctrl+h/l navigation. It does not merely check the Lua tables.

## Original-preservation contract

```sh
nvim --headless -u NONE -l tests/preservation.lua
python3 tests/personal_contract.py --nvim /path/to/nvim --clangd /path/to/clangd --report /tmp/personal-contract.json
```

The frozen inventory comes from original commit 0e9d664, not the cleanup.
149 original key/mode/context definitions are checked for presence; Plug action
strings and the critical legacy shortcuts are checked for their actual target.
The behavioral suite tests GG/undo/registers, Ko/Kw pickers, exact SDK settings,
Python hover, WA and existing Lua helper entry points. The original source hashes
and extraction script are in tests/baseline. The extractor takes an original
source directory and output JSON path; never regenerate the baseline from the
cleanup when validating a refactor.

## Fresh parser installation

```sh
python3 tests/parser_install.py --nvim /path/to/nvim --cli /path/to/tree-sitter --report /tmp/parser.json
```

Unlike the general integration harness, this downloads, generates, compiles and
loads a real LaTeX parser in isolated directories. It rejects deprecations and
warning notifications by default. `--allow-known-deprecation` explicitly permits only
the recorded vim.validate call from the locked official master installer; the report
still records deprecation_free=false and its traceback. The default plugin path is installations/plugins/nvim-treesitter.


## Deutsche Erklärungen und Erhalt ausführbarer Konfiguration

`python3 tests/documentation.py --nvim /pfad/zu/nvim --report /tmp/documentation.json`
prüft lokale Links und Notes-Zuordnung, vergleicht den Lua-Bytecode mit dem im
inneren ZIP enthaltenen vorherigen Cleanup und öffnet die neuen Erklärungen im
echten Docpair. Die ausdrücklich geänderten Einstiegspunkte, Plugin-Spezifikationen und
die dotnet-Prüfung in health.lua werden separat ausgewiesen. Die Originaldateien werden nur in ein temporäres
Verzeichnis extrahiert. Das große Sicherungsarchiv muss für diesen Vergleich im
Konfigurationsroot vorhanden sein.

## Real C# package installation

```sh
python3 tests/csharp_install.py --nvim /path/to/nvim --dotnet /path/to/dotnet --report /tmp/csharp.json
```

This separate integration test permits real Mason/NuGet/GitHub downloads. It
installs the two versions selected by the production spec in isolated directories,
checks that all original server entries remain, starts both installed executables,
and exercises csharp_ls on a real net8.0 project: attach, cross-file definition,
document symbols and member completion. Supply SDK 8.0.407 / runtime 8.0.14 for the
recorded compatibility baseline. This is not a test of Snap packaging or Pop!_OS.
Mason log notes are recorded separately; the pinned Mason revision has no NuGet
get_versions implementation, so explicit version selection logs that limitation
while the actual installation still succeeds.

Neovim 0.11 uses a native hit-enter prompt for LSP showMessage information. The
C# test confirms these prompts as a user would, preserves message history, and
records the number of confirmations. Production handlers and message levels are
unchanged; this input handling exists only in the integration test.

## Final sidecar and Git-management checks

```sh
python3 tests/final_regression.py --nvim /path/to/nvim --clangd /path/to/clangd --report /tmp/final.json
python3 tests/plugin_management.py --nvim /path/to/nvim --sources /tmp/final.json --report /tmp/plugins.json
python3 tests/syntax_integration.py --nvim /path/to/nvim --clangd /path/to/clangd --report /tmp/syntax.json
```

The first test verifies separate Notes, source preservation, links/history, reopening
configuration files and all diagnostic commands/Plug targets. The second performs real
remote clones with Lazy and checks locked revisions, followed by ordinary updates of
the three changed repositories and restoring all locked sources. It excludes runtime
configs and build hooks; other suites cover those. Generated untracked help tags are
recorded separately from modifications of tracked plugin sources.

The syntax integration test exercises C, Zig, Lua, Markdown and Neorg highlighting,
Neorg tasks and incremental selection. It reports functional success separately from
upstream deprecated API calls. It requires the Zig parser in addition to the parsers
listed above. The standalone Zoxide regression belongs to the published fork's tests;
its report distinguishes a deterministic CLI subprocess from a real zoxide database.

## Rückkehr nach Debug-Ende

```sh
nvim --headless -u NONE -i NONE -n -l tests/debug_return.lua
```

Der Test nutzt echte Neovim-Fenster und kontrolliert ausschließlich die DAP-Transportereignisse. Er benötigt kein Zigphony und keinen Debug-Adapter. Der Bericht des vorherigen Quellansicht-Fixes unter `tests/results/debug-return.json` enthält außerdem die getrennte Bedienprüfung mit echtem GDB/MI an einem QEMU-Ziel sowie die Regressionen für die gemeinsame Debug-Bedienung. Ein nativer Grafikdebug-Lauf ist dadurch nicht ersetzt.

## Fenstergrößen, Projekt-Schritt und Debug-Leiste

```sh
nvim --headless -u NONE -i NONE -n -l tests/debug_project.lua
```

Diese Prüfungen verwenden echte Fenster und kontrollierte DAP-Ereignisse:
ungleiche Splitgrößen, zusätzliche Fenster, Hintergrund-Tabs, Projektgrenzen,
symbolische Links, Rückkehr über mehrere Bibliotheksaufrufe, Haltepunkte,
Fehler, Threadwechsel, Zeit- und Schrittgrenzen sowie Adapterfähigkeiten und
Schaltflächenfarben. `tests/results/debug-workspace.json` trennt sie von den
Bedienprüfungen mit echter Zig-Standardbibliothek, echter Raylib-6.2-Grafik unter
Xvfb und GDB/MI über einen QEMU-TCP-Endpunkt. Die Grafikprüfung benutzt Software-
OpenGL; eine bestimmte GPU oder alle verfügbaren Adapter sind damit nicht geprüft.


### Eindeutige Debug-Konsole

Der Fix für `Invalid buffer id: -1` verwendet die tatsächliche Konsolen-ID aus `dap.repl.open()` statt einer mehrdeutigen Namenssuche. Alte ähnlich benannte Buffer müssen dafür nicht gelöscht werden. Wiederholtes Ein-/Ausblenden, ein weiterer Debug-Start sowie eine gelöschte oder entladene Konsole behalten die sechs vorgesehenen DAP-Fenster. Die Bedienung, Quellenrückkehr, Fensterproportionen und fähigkeitsabhängigen Symbole bleiben erhalten.

`tests/debug_repl.lua` prüft dies mit den wirklichen gepinnten DAP-Modulen. Der Bericht `tests/results/debug-repl.json` ergänzt echte GDB/MI-Bedienläufe: kleines Zig-Projekt, Raylib-Modell ohne Grafikfenster und Vimphony ohne Zigphony. Native Prozessverfolgung ist in der Prüfumgebung gesperrt; der echte Debugger steuert die Programme über QEMU/TCP. Ein Raylib-Grafikfenster und die anderen Adapter wurden für diesen Fix nicht erneut geprüft.


### Werte während des Debuggens

Im angehaltenen Programm bearbeitet e die Wertzeile unter dem Cursor im Normalmodus. Ein benannter Dialog übernimmt mit Enter und bricht mit Esc ohne Schreibauftrag ab. Gemeldete readOnly-/nicht verfügbare Werte sind grau und entsprechend beschriftet; konkrete Ablehnungen werden an der Feldzeile erklärt. Lange Pointerwerte bleiben innerhalb des Debug-Fensters. Die Anleitung steht in doc/guides/DEBUG.md, die kontrollierten und echten GDB/MI-Prüfungen in tests/results/debug-variables.json.
