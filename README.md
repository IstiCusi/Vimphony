<p align="center">
  <img src="vimphony.png" alt="Vimphony" width="820">
</p>

<p align="center"><strong>Code bearbeiten. Die Dokumentation direkt daneben.</strong></p>

<p align="center">
  <a href="#schnellstart">Schnellstart</a> ·
  <a href="#bedienung">Bedienung</a> ·
  <a href="#dokumentation">Dokumentation</a> ·
  <a href="#anpassen">Anpassen</a>
</p>

# Vimphony

Vimphony ist Phonons persönliche Neovim-Konfiguration: mit einer zentralen
Tastenverwaltung, Quelltext und Dokumentation in verbundenen Fenstern,
Sprachservern, C/C++-Projektprofilen und einer vorhandenen Debugger-Oberfläche.
**Gruber Darker** ist das Standardfarbschema.

Die Konfiguration lässt sich anhand ihrer eigenen Dateien erkunden:
**`K`** erklärt das Symbol unter dem Cursor, **`F1`** öffnet die Bedienhilfe,
und **`Space pp`** zeigt die Dokumentation zur geöffneten Konfigurationsdatei.

## Was enthalten ist

| Bereich | Werkzeuge und Funktionen |
|---|---|
| **Code** | LSP, nvim-cmp, Snippets, Conform und nvim-lint; Formatierung auf ausdrücklichen Aufruf |
| **Dokumentation** | [Docpair](https://github.com/IstiCusi/docpair.nvim), separate deutsche Notes, native Neovim-Hilfe und ein ausführliches PDF-Cheatsheet |
| **C und C++** | [Clective](https://github.com/IstiCusi/Clective.nvim): Projektprofile, Include-Pfade und dateibezogene Einstellungen; vorhandene Amiga-/NDK-/Oscar64-Profile |
| **Suchen und Navigieren** | Telescope, Oil, NvimTree, Leap und vim-tmux-navigator |
| **Git** | Gitsigns und LazyGit |
| **Debugging** | nvim-dap und nvim-dap-ui; vorhandene C/C++-/Zig-Konfigurationen für OpenDebugAD7 und GDB |
| **Notizen und Projekte** | Neorg, Vimwiki, Sitzungen, Terminals sowie C64-/KickAssembler-Werkzeuge |

Die Mindestversion im Code ist **Neovim 0.11.4**. Die mitgelieferten historischen
Prüfberichte verwenden 0.11.4 und 0.12.6; sie dokumentieren bestimmte Abläufe,
keine pauschale Freigabe aller Plugins für beliebige neuere Versionen.
Details stehen unter [Prüfungen und Grenzen](doc/guides/VALIDATION.md).

## Schnellstart

Wenn `~/.config/nvim` bereits existiert, diesen Ordner zunächst unter einem
anderen Namen sichern. Danach:

```bash
git clone https://github.com/IstiCusi/Vimphony.git ~/.config/nvim
nvim
```

Lazy richtet die Plugins beim ersten Start unter `installations/plugins` ein.
Downloads und Parser-Builds benötigen einen Internetzugang und die passenden
Werkzeuge. Anschließend Neovim neu starten und prüfen:

```vim
:Lazy restore
:checkhealth phonon
```

Benötigt werden zunächst Git, ein C-/C++-Compiler und die Build-Werkzeuge der
verwendeten Plugins. Für die Projektsuche gehören `ripgrep` und `fd`/`fdfind`
in den PATH. Python 3, Node.js, Tree-sitter-CLI, LuaRocks und weitere Programme
werden abhängig von den verwendeten Funktionen benötigt.

**[Die vollständige Installationsanleitung →](INSTALL.md)**

## Bedienung

`Space` ist die Leader-Taste. Die folgenden Belegungen stammen aus
[`lua/keymaps.lua`](lua/keymaps.lua); Groß- und Kleinschreibung unterscheiden sich.

| Taste | Aktion |
|---|---|
| **Strg+h / j / k / l** | Zwischen Fenstern wechseln, auch innerhalb von Docpair und über tmux-Grenzen |
| **Tab / Shift+Tab** | Nächster / vorheriger Reiter |
| **Space+Tab** | Nächster Puffer |
| **K** | Kontextinformation zum Symbol oder Eintrag |
| **F1 / Shift+F1** | Vimphony-Hilfe / Neovim-Hilfe |
| **Space ?** | Wirksame Tastenzuordnungen durchsuchen |
| **Space ff / fs** | Dateien finden / Projekttext durchsuchen |
| **Space ee** | Dateibaum öffnen oder schließen |
| **Space pp / pq** | Dokumentationspaar öffnen / schließen |
| **Space pm** | Dokumentationsansicht wechseln |
| **Space cf** | Aktuellen Puffer oder die Auswahl formatieren |
| **Space hg** | LazyGit öffnen |
| **Space Gb / Gc** | Breakpoint umschalten / starten, fortsetzen oder anhalten |
| **Space Go / Gi / GO** | Debugger: Step over / into / out |
| **Space Gp / ⇥ Projekt** | Bis zur nächsten eigenen Projektzeile weiterschreiten |
| **Space Gq** | Debugging beenden oder Startvorbereitung abbrechen |
| **Space Gu / GU** | Debug-Fenster zeigen / ausblenden; Sitzung bleibt aktiv |
| **Space GG** | Puffer leeren, ohne die Zwischenablage zu verändern; `u` macht es rückgängig |

Welche Aktionen verfügbar sind, hängt vom aktuellen Dateityp und den verbundenen
Werkzeugen ab. Which-Key zeigt die passenden Gruppen und Beschreibungen.

**[Vollständige Tastenreferenz →](doc/guides/KEYS.md)**

## Dokumentation

### Quelltext und Erklärung nebeneinander

1. Beispielsweise `lua/keymaps.lua` öffnen und **Space pp** drücken.
2. Links bleibt die Quelle, rechts erscheint ihre separate deutsche Erklärung.
3. Mit **Strg+h/l** das Fenster wechseln; **gx** folgt einem Dateiverweis.
4. **Space pb/pf** geht in der Verweishistorie zurück beziehungsweise vorwärts.
5. **Space pq** schließt das Paar; die geöffneten Dateien bleiben als Puffer erhalten.

**Notes** bearbeitet die separate Erklärungsdatei unter `.documented/`.
Die Ansichten **Text** und **Markdown** bearbeiten dagegen Quellkommentare.
Die kurzen Kommentare und englischen Tastenbeschreibungen bleiben im Code.

### Zum Nachschlagen

- [Bedienhilfe in Neovim](doc/phonon.txt) — auch über `F1` oder `:help phonon`.
- [Dateiindex](doc/guides/DATEIEN-DE.md) — Aufgaben und Zusammenhänge der Module.
- [49-seitiges Cheatsheet als PDF](doc/pdf/Neovim-Keybindings-Plugin-Cheatsheet-2026-11-22.pdf) — zum Lesen und Drucken.
- [Beispielprojekte](examples/README.md) — Docpair, Python-Hilfe, Neorg und weitere Abläufe.
- [Pluginquellen und Versionsgrenzen](doc/guides/PLUGIN-QUELLEN.md) — Quellen und festgehaltene Commits.

## Aufbau

| Pfad | Inhalt |
|---|---|
| [`init.lua`](init.lua) | Startreihenfolge der Konfiguration |
| [`lua/keymaps.lua`](lua/keymaps.lua) | Zentrale Tasten, Beschreibungen, Kontexte und Which-Key-Symbole |
| [`lua/config/`](lua/config) | Eigene Aktionen, Hilfen und Integration der Plugins |
| [`lua/plugins/`](lua/plugins) | Lazy-Spezifikationen und Plugin-Optionen |
| [`lua/modules/`](lua/modules) | Eigene Kommentar- und Druckfunktionen |
| [`.documented/`](.documented) | Erklärungen zu Root-Dateien; weitere Notes liegen neben ihren jeweiligen Quellen |
| [`doc/`](doc) | Hilfe, Anleitungen, Cheatsheet und erhaltene Lizenzen |
| [`tests/`](tests) | Tests und historische Prüfberichte |
| [`lazy-lock.json`](lazy-lock.json) | Festgehaltene Plugin-Commits |
| [`vimphony.png`](vimphony.png) | Das unveränderte Vimphony-Bild im Repository-Root |

`installations/` wird lokal angelegt und bleibt außerhalb von Git. Das gilt
auch für Sitzungen, Sicherungsarchive und temporäre Dateien. Die
`.documented/`-Verzeichnisse sind dagegen Teil der Dokumentation und werden versioniert.

## Anpassen

Die Konfiguration enthält bewusst persönliche Werkzeug- und SDK-Pfade.
Vor dem Einsatz auf einem anderen Rechner sind vor allem diese Stellen relevant:

| Einstellung | Datei |
|---|---|
| Tastaturbedienung und Menüs | [`lua/keymaps.lua`](lua/keymaps.lua) |
| Allgemeine Editoroptionen | [`lua/config/options.lua`](lua/config/options.lua) |
| C/C++-, Amiga-, NDK- und Oscar64-Profile | [`lua/plugins/clective.lua`](lua/plugins/clective.lua) |
| Sprachserver und lokale Toolchains | [`lua/config/lsp.lua`](lua/config/lsp.lua) |
| OpenDebugAD7- und GDB-Pfade | [`lua/plugins/nvim-dap.lua`](lua/plugins/nvim-dap.lua) |
| KickAssembler-JAR | [`lua/plugins/kickassembler.lua`](lua/plugins/kickassembler.lua) |
| Neorg-Arbeitsverzeichnis | [`lua/plugins/neorg.lua`](lua/plugins/neorg.lua) |

`:checkhealth phonon` nennt fehlende Programme und persönliche Pfade.
Debugger und SDKs werden nicht mitgeliefert. Die Diagnostikanzeige und Copilot
starten wie im persönlichen Setup **ausgeschaltet**; **Space nd** beziehungsweise
**Space cp** schaltet sie um.

## Wartung

Mit **`:Lazy restore`** werden die Commits aus der Lockdatei wiederhergestellt.
**`:Lazy update`** lädt neuere Pluginstände und verändert die Lockdatei.
Die installierten Plugin-Repositories gehören weiterhin Lazy; eigene Anpassungen
liegen in `lua/`.

Die vorhandenen Berichte unter [`tests/results/`](tests/results) dokumentieren
frühere Prüfungen. Die Erstellung dieses Repositories verändert den ausführbaren
Lua-Code und die Lockdatei nicht. Hinweise zum erneuten Testen stehen in
[`tests/README.md`](tests/README.md); neue Berichte können außerhalb des Checkouts,
beispielsweise unter `/tmp`, geschrieben werden.

Das große Archiv früherer Originalstände bleibt außerhalb des Git-Repositories.
[Sicherung und historische Vergleiche](doc/guides/SICHERUNG-DE.md) erklärt,
wann es für einen Vergleich benötigt wird.

[Repository pflegen und den ersten Stand pushen →](doc/guides/GIT.md)

Die gemeinsame [Debugger-Bedienung](doc/guides/DEBUG.md) gilt mit und ohne Zigphony.


### Eindeutige Debug-Konsole

Der Fix für `Invalid buffer id: -1` verwendet die tatsächliche Konsolen-ID aus `dap.repl.open()` statt einer mehrdeutigen Namenssuche. Alte ähnlich benannte Buffer müssen dafür nicht gelöscht werden. Wiederholtes Ein-/Ausblenden, ein weiterer Debug-Start sowie eine gelöschte oder entladene Konsole behalten die sechs vorgesehenen DAP-Fenster. Die Bedienung, Quellenrückkehr, Fensterproportionen und fähigkeitsabhängigen Symbole bleiben erhalten.

`tests/debug_repl.lua` prüft dies mit den wirklichen gepinnten DAP-Modulen. Der Bericht `tests/results/debug-repl.json` ergänzt echte GDB/MI-Bedienläufe: kleines Zig-Projekt, Raylib-Modell ohne Grafikfenster und Vimphony ohne Zigphony. Native Prozessverfolgung ist in der Prüfumgebung gesperrt; der echte Debugger steuert die Programme über QEMU/TCP. Ein Raylib-Grafikfenster und die anderen Adapter wurden für diesen Fix nicht erneut geprüft.


### Werte während des Debuggens

Im angehaltenen Programm bearbeitet e die Wertzeile unter dem Cursor im Normalmodus. Ein benannter Dialog übernimmt mit Enter und bricht mit Esc ohne Schreibauftrag ab. Gemeldete readOnly-/nicht verfügbare Werte sind grau und entsprechend beschriftet; konkrete Ablehnungen werden an der Feldzeile erklärt. Lange Pointerwerte bleiben innerhalb des Debug-Fensters. Die Anleitung steht in doc/guides/DEBUG.md, die kontrollierten und echten GDB/MI-Prüfungen in tests/results/debug-variables.json.
