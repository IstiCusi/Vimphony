# Vimphony installieren

Vimphony ist ein vollständiger Neovim-Konfigurationsordner. Ein zusätzliches
Installationsskript ist nicht erforderlich. Die Konfiguration verlangt mindestens
Neovim 0.11.4; historische Verhaltenstests unter 0.12.6 und die jeweiligen Grenzen
sind in [VALIDATION.md](doc/guides/VALIDATION.md) festgehalten.

## 1. Vorhandene Konfiguration behalten

Neovim schließen. Falls `~/.config/nvim` schon existiert, den ganzen Ordner unter
einem freien Namen sichern, beispielsweise `~/.config/nvim-vor-vimphony`.
Nicht über eine bestehende Konfiguration kopieren: Alte Plugin-Spezifikationen
könnten sonst zusätzlich geladen werden.

## 2. Repository an den Konfigurationsort klonen

Für den üblichen Neovim-Konfigurationspfad:

```bash
git clone https://github.com/IstiCusi/Vimphony.git ~/.config/nvim
```

Bei einem eigenen `XDG_CONFIG_HOME` oder `NVIM_APPNAME` muss der Zielordner dem
Ergebnis von `:echo stdpath('config')` entsprechen. Aus dem vorbereiteten
Git-Archiv kann stattdessen der vollständige Ordner `Vimphony` einschließlich
seines `.git`-Verzeichnisses an diesen Ort übernommen werden.

## 3. Werkzeuge bereitstellen

- Git für Lazy und die Plugin-Repositories.
- C- und C++-Compiler sowie die Build-Werkzeuge der verwendeten Plugins.
- `ripgrep` und `fd` oder `fdfind` für die Projektsuche.
- Tree-sitter-CLI und LuaRocks für die betreffenden Parser-/Plugin-Builds.
- Python 3 und Node.js für die Funktionen, die sie verwenden.

Weitere Programme sind funktionsbezogen: etwa `clangd`, LazyGit, Zoxide, .NET,
GDB/OpenDebugAD7, ImageMagick, Druckwerkzeuge oder persönliche SDKs. Die
[Quellenübersicht](doc/guides/PLUGIN-QUELLEN.md) und `:checkhealth phonon`
beschreiben den vorhandenen Stand. Diese Programme sind keine mitgelieferten Binärdateien.

Die beibehaltene Treesitter-master-Schnittstelle wird von Neorg und der
inkrementellen Auswahl verwendet. Ein Wechsel auf eine andere Treesitter-API
ist keine reine Versionsänderung; die bestehende Lockdatei zunächst verwenden.

## 4. Erster Start

```bash
nvim
```

Lazy richtet sich und die Plugins unter `installations/plugins` ein. Parser und
Mason-Werkzeuge können beim ersten Start weitere Downloads und Builds auslösen.
Die Vorgänge abschließen lassen. Danach:

```vim
:Lazy restore
```

Nach dem Abschluss Neovim neu starten und prüfen:

```vim
:messages
:checkhealth phonon
```

`installations/plugins`, `installations/mason` und `installations/treesitter`
werden lokal verwaltet und nicht eingecheckt. Bestehende persönliche Sitzungen
können gezielt aus der Sicherung übernommen werden.

## 5. Persönliche Pfade prüfen

Besonders relevant sind `lua/config/lsp.lua`, `lua/plugins/clective.lua`,
`lua/plugins/nvim-dap.lua`, `lua/plugins/kickassembler.lua` und das
Neorg-Arbeitsverzeichnis. Darin stehen unter anderem persönliche Amiga-/NDK-/
Oscar64-Pfade und lokale Debug-Adapter. Fehlende optionale Programme sind im
Healthcheck ihrer jeweiligen Funktion zugeordnet.

## 6. Die Bedienung ausprobieren

1. `lua/keymaps.lua` öffnen und **Space pp** drücken: Die separate deutsche
   Erklärung erscheint neben der Quelle.
2. Mit **Strg+h/l** das Fenster wechseln, mit **gx** einem Dateiverweis folgen.
3. **Space pb/pf** geht in der Dokumentationshistorie zurück/vor; **Space pq**
   schließt das Paar.
4. **F1** öffnet die Vimphony-Hilfe, **K** die kontextbezogene Information.
5. **Space GG** und anschließend `u` an einem Testpuffer ausprobieren.

## Wenn der Norg-Parser beim C++-Build abbricht

Beginnt ein fehlgeschlagener Compileraufruf nur mit `-c src/scanner.cc`, fehlt
der C++-Compilername. Zuerst prüfen:

```bash
command -v gcc g++
```

Mit vorhandenen GNU-Compilern Neovim für diesen Build ausdrücklich so starten:

```bash
CC=gcc CXX=g++ CXXFLAGS='-O2 -fPIC' nvim
```

Anschließend in Neovim:

```vim
:Lazy build tree-sitter-norg
```

Die Ausgabe sollte nun einen C++-Compiler vor `-c` nennen. Die Compilerangaben
gelten für diesen Start; der erfolgreich installierte Parser bleibt erhalten.

## Aktualisieren

Eigene Änderungen vor dem Aktualisieren committen oder anderweitig sichern.
`:Lazy restore` verwendet die bestehende Lockdatei; `:Lazy update` wählt neuere
Pluginstände. Das alte Sicherungs-ZIP ist nicht Teil des Repositories und wird
für eine normale Installation nicht benötigt.
