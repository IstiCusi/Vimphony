# Eigene Dateien und ihre deutschen Erklärungen

Die ausführlichen Erklärungen liegen in externen `.documented/*_info`.
`Space pp` öffnet die Notiz zur jeweiligen Quelldatei. Fremde Pluginquellen
werden von Lazy geladen und gehören nicht zu dieser Inventur. Die Notizen
sind keine ausführbaren Lua-Dateien.

Die frühere `lua/plugins/zig-tools.lua` ist im aktuellen Upload nicht enthalten.
Ihre [historische Erklärung](../../lua/plugins/.documented/zig-tools.lua_info)
bleibt erhalten. Sicherungsarchive sind unter [Sicherung](SICHERUNG-DE.md) erläutert.

| Datei | Zweck | Externe Erklärung |
| --- | --- | --- |
| [.gitattributes](../../.gitattributes) | Einheitliche LF-Zeilenenden und unveränderte Behandlung von Binärdateien. | [Notes](../../.documented/.gitattributes_info) |
| [.gitignore](../../.gitignore) | Installationen und persönliche Laufzeitdaten aus Git heraushalten | [Notes](../../.documented/.gitignore_info) |
| [.luacheckrc](../../.luacheckrc) | Statische Lua-Prüfung | [Notes](../../.documented/.luacheckrc_info) |
| [.stignore](../../.stignore) | Bisheriger Syncthing-Ausschluss | [Notes](../../.documented/.stignore_info) |
| [.stylua.toml](../../.stylua.toml) | Formatierungsregeln für Lua | [Notes](../../.documented/.stylua.toml_info) |
| [INSTALL.md](../../INSTALL.md) | Installation des Git-Repositories und Behandlung einer bestehenden Konfiguration; kein Installationsskript. | [Notes](../../.documented/INSTALL.md_info) |
| [README.md](../../README.md) | Startpunkt mit Struktur, Benutzung, Kernabläufen und Wartungsregeln. | [Notes](../../.documented/README.md_info) |
| [SCRATCH.md](../../SCRATCH.md) | Deine persönliche Startnotiz | [Notes](../../.documented/SCRATCH.md_info) |
| [config-manifest.json](../../config-manifest.json) | Prüfsummenverzeichnis der Repository-Dateien; enthält Pfad, Größe und SHA-256 ohne eigene Prüfsumme. | [Notes](../../.documented/config-manifest.json_info) |
| [doc/documentation-inventory.json](../documentation-inventory.json) | Maschinenlesbare Zuordnung von eigener Quelldatei, Aufgabe und Docpair-Notiz. documentation.py prüft damit das Vorhandensein und die lokalen Verweise. Die Daten bestimmen keine Tastenkombinationen und laden keine Plugins. | [Notes](../.documented/documentation-inventory.json_info) |
| [doc/guides/CLEANUP-AUDIT.md](CLEANUP-AUDIT.md) | Genaue Änderungsliste und Grenzen dieses Durchgangs. | [Notes](.documented/CLEANUP-AUDIT.md_info) |
| [doc/guides/CSHARP.md](CSHARP.md) | C#-Installation mit deinem .NET-SDK 8 | [Notes](.documented/CSHARP.md_info) |
| [doc/guides/DATEIEN-DE.md](DATEIEN-DE.md) | Verzeichnis aller eigenen Setup-Dateien mit Aufgabe und Link zur zugehörigen deutschen Docpair-Notiz. Die Quelle steht links, die ausführliche Dateierklärung rechts. Installierte fremde Pluginquellen werden über das Quellenverzeichnis und deren eigene Dokumentation erklärt. | [Notes](.documented/DATEIEN-DE.md_info) |
| [doc/guides/GIT.md](GIT.md) | Repository-Übergabe, erster Push und laufende Pflege von Vimphony. | [Notes](.documented/GIT.md_info) |
| [doc/guides/KEYS.md](KEYS.md) | Ausführliche Bedienreferenz der zentralen Tastentabellen; englische Aktionsnamen bleiben erhalten. | [Notes](.documented/KEYS.md_info) |
| [doc/guides/PLUGIN-QUELLEN.md](PLUGIN-QUELLEN.md) | Quellen, echte Basiscommits, lokale Fixes, Update-Sperren und externe Voraussetzungen. | [Notes](.documented/PLUGIN-QUELLEN.md_info) |
| [doc/guides/REMOVED_FILES.md](REMOVED_FILES.md) | Verweist auf die vollständige Auslagerung und unterscheidet alte von aktuellen Prüfberichten. | [Notes](.documented/REMOVED_FILES.md_info) |
| [doc/guides/SICHERUNG-DE.md](SICHERUNG-DE.md) | Historische Sicherungsstände und ihre Verwendung außerhalb des Git-Repositories. | [Notes](.documented/SICHERUNG-DE.md_info) |
| [doc/guides/VALIDATION.md](VALIDATION.md) | Aktueller Prüfbericht mit tatsächlich gelaufenen Versionen, Ergebnissen und Einschränkungen. | [Notes](.documented/VALIDATION.md_info) |
| [doc/licenses/toggle-lsp-diagnostics.LICENSE](../licenses/toggle-lsp-diagnostics.LICENSE) | Lizenz des übernommenen Diagnose-Moduls | [Notes](../licenses/.documented/toggle-lsp-diagnostics.LICENSE_info) |
| [doc/pdf/Neovim-Keybindings-Plugin-Cheatsheet-2026-11-22.pdf](../pdf/Neovim-Keybindings-Plugin-Cheatsheet-2026-11-22.pdf) | Druckbarer Tastenatlas: 49 Seiten mit Plugin-Übersicht, Grafiken und 753 erläuterten Einträgen. | [Notes](../pdf/.documented/Neovim-Keybindings-Plugin-Cheatsheet-2026-11-22.pdf_info) |
| [doc/phonon.txt](../phonon.txt) | Eingebaute Konfigurationshilfe für F1 | [Notes](../.documented/phonon.txt_info) |
| [doc/tags](../tags) | Index der Neovim-Hilfe | [Notes](../.documented/tags_info) |
| [examples/README.md](../../examples/README.md) | Anleitung für die mitgelieferten Beispieldateien und ihre vorgesehenen Tasten. | [Notes](../../examples/.documented/README.md_info) |
| [examples/context-demo.java](../../examples/context-demo.java) | Java-Kontext zum Gegenprüfen: Clective-Tasten sollen hier nicht allein wegen vorher geöffneter C-Dateien erscheinen. | [Notes](../../examples/.documented/context-demo.java_info) |
| [examples/docpair-demo.c](../../examples/docpair-demo.c) | C-Beispiel mit äußeren und inneren Kommentaren für die Zuordnung von Docpair-Ansichten. | [Notes](../../examples/.documented/docpair-demo.c_info) |
| [examples/help-demo.py](../../examples/help-demo.py) | Python-Beispiel für lokale Dokumentation und Interpreter-/Hilfekontext. | [Notes](../../examples/.documented/help-demo.py_info) |
| [examples/sdk/exec/demo.h](../../examples/sdk/exec/demo.h) | Kleiner Beispielheader für Include-Navigation; kein Ersatz für dein Amiga-SDK. | [Notes](../../examples/sdk/exec/.documented/demo.h_info) |
| [examples/tasks.norg](../../examples/tasks.norg) | Aufgabenbeispiel für Neorg und seine ausschließlich dort geltenden Tasten. | [Notes](../../examples/.documented/tasks.norg_info) |
| [init.lua](../../init.lua) | Einstieg und Reihenfolge des gesamten Setups | [Notes](../../.documented/init.lua_info) |
| [lazy-lock.json](../../lazy-lock.json) | Festgelegte Plugin-Commits | [Notes](../../.documented/lazy-lock.json_info) |
| [lua/config/actions.lua](../../lua/config/actions.lua) | Ausführung der allgemeinen Tastaturaktionen | [Notes](../../lua/config/.documented/actions.lua_info) |
| [lua/config/commands.lua](../../lua/config/commands.lua) | Eigene Ex-Befehle und erhaltene Lua-Einstiegspunkte | [Notes](../../lua/config/.documented/commands.lua_info) |
| [lua/config/compat.lua](../../lua/config/compat.lua) | Begrenzte Anpassungen an Versionsunterschiede | [Notes](../../lua/config/.documented/compat.lua_info) |
| [lua/config/diagnostics.lua](../../lua/config/diagnostics.lua) | Persönliche Diagnoseanzeige ohne verändertes Fremdplugin | [Notes](../../lua/config/.documented/diagnostics.lua_info) |
| [lua/config/docpair.lua](../../lua/config/docpair.lua) | Vorhandene externe Notiz mit Space pp öffnen | [Notes](../../lua/config/.documented/docpair.lua_info) |
| [lua/config/help.lua](../../lua/config/help.lua) | K, F1, Handbuch und lokale Python-Dokumentation | [Notes](../../lua/config/.documented/help.lua_info) |
| [lua/config/lazy.lua](../../lua/config/lazy.lua) | Plugin-Download und Installationsort | [Notes](../../lua/config/.documented/lazy.lua_info) |
| [lua/config/links.lua](../../lua/config/links.lua) | Gemeinsamer Einstieg für gx | [Notes](../../lua/config/.documented/links.lua_info) |
| [lua/config/lsp.lua](../../lua/config/lsp.lua) | Sprachserver und persönliche Toolchains | [Notes](../../lua/config/.documented/lsp.lua_info) |
| [lua/config/oil.lua](../../lua/config/oil.lua) | Darstellung und Bedienregeln von Oil | [Notes](../../lua/config/.documented/oil.lua_info) |
| [lua/config/options.lua](../../lua/config/options.lua) | Grundverhalten des Editors | [Notes](../../lua/config/.documented/options.lua_info) |
| [lua/config/paths.lua](../../lua/config/paths.lua) | Dateisuche für Python und Lua | [Notes](../../lua/config/.documented/paths.lua_info) |
| [lua/config/rootmeta.lua](../../lua/config/rootmeta.lua) | Projektmetadaten in einem ausdrücklich angelegten .nvim-Verzeichnis | [Notes](../../lua/config/.documented/rootmeta.lua_info) |
| [lua/config/scratch.lua](../../lua/config/scratch.lua) | Startnotiz ohne Verlust ungespeicherter Änderungen | [Notes](../../lua/config/.documented/scratch.lua_info) |
| [lua/config/treesitter_queries.lua](../../lua/config/treesitter_queries.lua) | Query-Kompatibilität für den bisherigen Treesitter-Branch | [Notes](../../lua/config/.documented/treesitter_queries.lua_info) |
| [lua/config/zig_links.lua](../../lua/config/zig_links.lua) | Persönliche AnyZig- und Dateiverweise | [Notes](../../lua/config/.documented/zig_links.lua_info) |
| [lua/keymaps.lua](../../lua/keymaps.lua) | Zentrale Tasten, Kontexte und Which-Key-Symbole | [Notes](../../lua/.documented/keymaps.lua_info) |
| [lua/modules/delete-comment.lua](../../lua/modules/delete-comment.lua) | Bisheriger zeilenweiser Kommentar-Entferner | [Notes](../../lua/modules/.documented/delete-comment.lua_info) |
| [lua/modules/print.lua](../../lua/modules/print.lua) | Druck eines aktuellen Puffer-Schnappschusses | [Notes](../../lua/modules/.documented/print.lua_info) |
| [lua/phonon/health.lua](../../lua/phonon/health.lua) | Nachvollziehbare Prüfung der persönlichen Voraussetzungen | [Notes](../../lua/phonon/.documented/health.lua_info) |
| [lua/plugins/auto-session.lua](../../lua/plugins/auto-session.lua) | Sitzungen ausdrücklich speichern und wiederherstellen | [Notes](../../lua/plugins/.documented/auto-session.lua_info) |
| [lua/plugins/autopairs.lua](../../lua/plugins/autopairs.lua) | Klammerpaare und Completion zusammenführen | [Notes](../../lua/plugins/.documented/autopairs.lua_info) |
| [lua/plugins/bufferline.lua](../../lua/plugins/bufferline.lua) | Reiterleiste oberhalb der Fenster | [Notes](../../lua/plugins/.documented/bufferline.lua_info) |
| [lua/plugins/c64.lua](../../lua/plugins/c64.lua) | Zusätzliches C64-Farbschema | [Notes](../../lua/plugins/.documented/c64.lua_info) |
| [lua/plugins/catppuccin.lua](../../lua/plugins/catppuccin.lua) | Zusätzlich verfügbares Farbschema | [Notes](../../lua/plugins/.documented/catppuccin.lua_info) |
| [lua/plugins/clective.lua](../../lua/plugins/clective.lua) | C/C++-Profile mit Sprache und SDK-Pfaden | [Notes](../../lua/plugins/.documented/clective.lua_info) |
| [lua/plugins/cmake.lua](../../lua/plugins/cmake.lua) | CMake-Buildablauf | [Notes](../../lua/plugins/.documented/cmake.lua_info) |
| [lua/plugins/comment.lua](../../lua/plugins/comment.lua) | Kommentare passend zum Dateityp umschalten | [Notes](../../lua/plugins/.documented/comment.lua_info) |
| [lua/plugins/copilot.lua](../../lua/plugins/copilot.lua) | Optional aktivierbare KI-Vervollständigung | [Notes](../../lua/plugins/.documented/copilot.lua_info) |
| [lua/plugins/docpair.lua](../../lua/plugins/docpair.lua) | Quelle und Dokumentation als Fensterpaar | [Notes](../../lua/plugins/.documented/docpair.lua_info) |
| [lua/plugins/dressing.lua](../../lua/plugins/dressing.lua) | Eingaben und Auswahlfenster gestalten | [Notes](../../lua/plugins/.documented/dressing.lua_info) |
| [lua/plugins/formating.lua](../../lua/plugins/formating.lua) | Formatierung auf ausdrücklichen Aufruf | [Notes](../../lua/plugins/.documented/formating.lua_info) |
| [lua/plugins/gitsigns.lua](../../lua/plugins/gitsigns.lua) | Git-Änderungen im aktuellen Puffer | [Notes](../../lua/plugins/.documented/gitsigns.lua_info) |
| [lua/plugins/godbolt.lua](../../lua/plugins/godbolt.lua) | Compiler Explorer aus dem Editor | [Notes](../../lua/plugins/.documented/godbolt.lua_info) |
| [lua/plugins/gruber.lua](../../lua/plugins/gruber.lua) | Aktives persönliches Farbschema | [Notes](../../lua/plugins/.documented/gruber.lua_info) |
| [lua/plugins/harpoon.lua](../../lua/plugins/harpoon.lua) | Schneller Wechsel zwischen gemerkten Dateien | [Notes](../../lua/plugins/.documented/harpoon.lua_info) |
| [lua/plugins/highlightedyank.lua](../../lua/plugins/highlightedyank.lua) | Kopierten Bereich kurz hervorheben | [Notes](../../lua/plugins/.documented/highlightedyank.lua_info) |
| [lua/plugins/image.lua](../../lua/plugins/image.lua) | Bilder in Markdown und Neorg | [Notes](../../lua/plugins/.documented/image.lua_info) |
| [lua/plugins/indent.lua](../../lua/plugins/indent.lua) | Einrückungslinien bei Bedarf | [Notes](../../lua/plugins/.documented/indent.lua_info) |
| [lua/plugins/kickassembler.lua](../../lua/plugins/kickassembler.lua) | C64-Assembler und zugehörige Handbuchseiten | [Notes](../../lua/plugins/.documented/kickassembler.lua_info) |
| [lua/plugins/kitty.lua](../../lua/plugins/kitty.lua) | Kitty-Scrollback in Neovim bearbeiten | [Notes](../../lua/plugins/.documented/kitty.lua_info) |
| [lua/plugins/lazydev.lua](../../lua/plugins/lazydev.lua) | Lua-Entwicklung für Neovim | [Notes](../../lua/plugins/.documented/lazydev.lua_info) |
| [lua/plugins/lazygit.lua](../../lua/plugins/lazygit.lua) | Git-Oberfläche im Editor | [Notes](../../lua/plugins/.documented/lazygit.lua_info) |
| [lua/plugins/leap.lua](../../lua/plugins/leap.lua) | Sprünge zu sichtbaren Zielen | [Notes](../../lua/plugins/.documented/leap.lua_info) |
| [lua/plugins/linting.lua](../../lua/plugins/linting.lua) | Lint-Ergebnisse mit dem gewählten C/C++-Kontext | [Notes](../../lua/plugins/.documented/linting.lua_info) |
| [lua/plugins/lspconfig.lua](../../lua/plugins/lspconfig.lua) | Serverdefinitionen und zentrale LSP-Aktivierung | [Notes](../../lua/plugins/.documented/lspconfig.lua_info) |
| [lua/plugins/lualine.lua](../../lua/plugins/lualine.lua) | Statuszeile mit deinen Profil- und Zustandsanzeigen | [Notes](../../lua/plugins/.documented/lualine.lua_info) |
| [lua/plugins/markdown.lua](../../lua/plugins/markdown.lua) | Markdown im Puffer lesbar darstellen | [Notes](../../lua/plugins/.documented/markdown.lua_info) |
| [lua/plugins/mason.lua](../../lua/plugins/mason.lua) | Programme für LSP, Formatierung und Linting | [Notes](../../lua/plugins/.documented/mason.lua_info) |
| [lua/plugins/nable.lua](../../lua/plugins/nable.lua) | Mathematische Ausdrücke darstellen | [Notes](../../lua/plugins/.documented/nable.lua_info) |
| [lua/plugins/neorg.lua](../../lua/plugins/neorg.lua) | Strukturierte Notizen und bisherige Arbeitsumgebung | [Notes](../../lua/plugins/.documented/neorg.lua_info) |
| [lua/plugins/nim-nio.lua](../../lua/plugins/nim-nio.lua) | Asynchrone Infrastruktur | [Notes](../../lua/plugins/.documented/nim-nio.lua_info) |
| [lua/plugins/nvim-cmp.lua](../../lua/plugins/nvim-cmp.lua) | Vervollständigungsmenü und Snippets | [Notes](../../lua/plugins/.documented/nvim-cmp.lua_info) |
| [lua/plugins/nvim-dap.lua](../../lua/plugins/nvim-dap.lua) | Debugging für C, C++ und Zig | [Notes](../../lua/plugins/.documented/nvim-dap.lua_info) |
| [lua/plugins/nvim-tree.lua](../../lua/plugins/nvim-tree.lua) | Alternativer Dateibaum | [Notes](../../lua/plugins/.documented/nvim-tree.lua_info) |
| [lua/plugins/oil.lua](../../lua/plugins/oil.lua) | Lazy-Einbindung des Verzeichnis-Editors | [Notes](../../lua/plugins/.documented/oil.lua_info) |
| [lua/plugins/simple.lua](../../lua/plugins/simple.lua) | Gemeinsame Bibliothek und einheitliche Fensternavigation | [Notes](../../lua/plugins/.documented/simple.lua_info) |
| [lua/plugins/substitute.lua](../../lua/plugins/substitute.lua) | Text durch Registerinhalt ersetzen | [Notes](../../lua/plugins/.documented/substitute.lua_info) |
| [lua/plugins/surround.lua](../../lua/plugins/surround.lua) | Umgebende Klammern und Zeichen bearbeiten | [Notes](../../lua/plugins/.documented/surround.lua_info) |
| [lua/plugins/telescope.lua](../../lua/plugins/telescope.lua) | Datei-, Text- und Verzeichnissuche | [Notes](../../lua/plugins/.documented/telescope.lua_info) |
| [lua/plugins/todo.lua](../../lua/plugins/todo.lua) | TODO, MARK und FIXED sichtbar machen | [Notes](../../lua/plugins/.documented/todo.lua_info) |
| [lua/plugins/toggleterm.lua](../../lua/plugins/toggleterm.lua) | Wiederverwendbares Terminalfenster | [Notes](../../lua/plugins/.documented/toggleterm.lua_info) |
| [lua/plugins/tokyonight.lua](../../lua/plugins/tokyonight.lua) | Aufbewahrte persönliche Tokyo-Night-Farbpalette | [Notes](../../lua/plugins/.documented/tokyonight.lua_info) |
| [lua/plugins/trailingspace.lua](../../lua/plugins/trailingspace.lua) | Leerraum am Zeilenende anzeigen | [Notes](../../lua/plugins/.documented/trailingspace.lua_info) |
| [lua/plugins/treemove.lua](../../lua/plugins/treemove.lua) | Zeilen und Auswahlen verschieben | [Notes](../../lua/plugins/.documented/treemove.lua_info) |
| [lua/plugins/treesitter.lua](../../lua/plugins/treesitter.lua) | Parser, Syntaxbereiche und inkrementelle Auswahl | [Notes](../../lua/plugins/.documented/treesitter.lua_info) |
| [lua/plugins/trouble.lua](../../lua/plugins/trouble.lua) | Diagnosen und Fundstellen als Liste | [Notes](../../lua/plugins/.documented/trouble.lua_info) |
| [lua/plugins/venv-selector.lua](../../lua/plugins/venv-selector.lua) | Python-Umgebung auswählen und Suchpfade nachführen | [Notes](../../lua/plugins/.documented/venv-selector.lua_info) |
| [lua/plugins/vim-easy-align.lua](../../lua/plugins/vim-easy-align.lua) | Text an Trennzeichen ausrichten | [Notes](../../lua/plugins/.documented/vim-easy-align.lua_info) |
| [lua/plugins/vim-maximizer.lua](../../lua/plugins/vim-maximizer.lua) | Ein Fenster vorübergehend maximieren | [Notes](../../lua/plugins/.documented/vim-maximizer.lua_info) |
| [lua/plugins/vim-visual-multi.lua](../../lua/plugins/vim-visual-multi.lua) | Mehrere Textstellen gleichzeitig bearbeiten | [Notes](../../lua/plugins/.documented/vim-visual-multi.lua_info) |
| [lua/plugins/vimwiki.lua](../../lua/plugins/vimwiki.lua) | Vorhandenes Wiki mit eigenen lokalen Tasten | [Notes](../../lua/plugins/.documented/vimwiki.lua_info) |
| [lua/plugins/whichkey.lua](../../lua/plugins/whichkey.lua) | Sichtbare Hilfe zu begonnenen Tastenkombinationen | [Notes](../../lua/plugins/.documented/whichkey.lua_info) |
| [lua/rootmeta.lua](../../lua/rootmeta.lua) | Kompatibler alter Modulname | [Notes](../../lua/.documented/rootmeta.lua_info) |
| [lua/toggle_lsp_diagnostics.lua](../../lua/toggle_lsp_diagnostics.lua) | Kompatibilitätsname für die erhaltenen Diagnostik-Schalter | [Notes](../../lua/.documented/toggle_lsp_diagnostics.lua_info) |
| [scripts/python-help.py](../../scripts/python-help.py) | Lokale Python-Dokumentation ohne Ausführen der bearbeiteten Datei | [Notes](../../scripts/.documented/python-help.py_info) |
| [tests/README.md](../../tests/README.md) | Aufrufe, Voraussetzungen und bewusste Ersetzungen der Regressionssuite. | [Notes](../../tests/.documented/README.md_info) |
| [tests/baseline/clective-settings.json](../../tests/baseline/clective-settings.json) | Prüfdatei: baseline/clective-settings.json | [Notes](../../tests/baseline/.documented/clective-settings.json_info) |
| [tests/baseline/extract-original.lua](../../tests/baseline/extract-original.lua) | Prüfdatei: baseline/extract-original.lua | [Notes](../../tests/baseline/.documented/extract-original.lua_info) |
| [tests/baseline/original-bindings.json](../../tests/baseline/original-bindings.json) | Prüfdatei: baseline/original-bindings.json | [Notes](../../tests/baseline/.documented/original-bindings.json_info) |
| [tests/baseline/source-hashes.json](../../tests/baseline/source-hashes.json) | Prüfdatei: baseline/source-hashes.json | [Notes](../../tests/baseline/.documented/source-hashes.json_info) |
| [tests/bootstrap.lua](../../tests/bootstrap.lua) | Prüfdatei: bootstrap.lua | [Notes](../../tests/.documented/bootstrap.lua_info) |
| [tests/bootstrap_install.py](../../tests/bootstrap_install.py) | Erste Lazy-Installation gegen die Lockdatei prüfen | [Notes](../../tests/.documented/bootstrap_install.py_info) |
| [tests/csharp_install.py](../../tests/csharp_install.py) | Echter Mason- und C#-Integrationstest | [Notes](../../tests/.documented/csharp_install.py_info) |
| [tests/docpair_navigation.py](../../tests/docpair_navigation.py) | Prüfdatei: docpair_navigation.py | [Notes](../../tests/.documented/docpair_navigation.py_info) |
| [tests/documentation.py](../../tests/documentation.py) | Notizzuordnung, Querverweise und Erhalt ausführbarer Lua-Dateien | [Notes](../../tests/.documented/documentation.py_info) |
| [tests/final_regression.py](../../tests/final_regression.py) | Externe Notizen und erhaltene Diagnosefunktionen gemeinsam testen | [Notes](../../tests/.documented/final_regression.py_info) |
| [tests/fix_whitespace.lua](../../tests/fix_whitespace.lua) | Regressionstest für FixWhiteSpace, Bildpositionen und Undo-Verhalten. | [Notes](../../tests/.documented/fix_whitespace.lua_info) |
| [tests/help.py](../../tests/help.py) | Prüfdatei: help.py | [Notes](../../tests/.documented/help.py_info) |
| [tests/keymaps.lua](../../tests/keymaps.lua) | Prüfdatei: keymaps.lua | [Notes](../../tests/.documented/keymaps.lua_info) |
| [tests/lsp_fixture.py](../../tests/lsp_fixture.py) | Prüfdatei: lsp_fixture.py | [Notes](../../tests/.documented/lsp_fixture.py_info) |
| [tests/main.norg](../../tests/main.norg) | Erhaltene Neorg-Beispiel-/Prüfdatei; Dokumentinhalt wird nicht beim Start als Lua ausgeführt. | [Notes](../../tests/.documented/main.norg_info) |
| [tests/parser_install.py](../../tests/parser_install.py) | Echte Parsererzeugung mit gesondertem Deprecation-Befund | [Notes](../../tests/.documented/parser_install.py_info) |
| [tests/personal_contract.py](../../tests/personal_contract.py) | Prüfdatei: personal_contract.py | [Notes](../../tests/.documented/personal_contract.py_info) |
| [tests/picture.norg](../../tests/picture.norg) | Erhaltenes Neorg-Bildbeispiel; sichtbare Bilder benötigen die reale Kitty-/ImageMagick-Umgebung. | [Notes](../../tests/.documented/picture.norg_info) |
| [tests/plugin_management.py](../../tests/plugin_management.py) | Frische Lazy-Installation, Update und Restore prüfen | [Notes](../../tests/.documented/plugin_management.py_info) |
| [tests/preservation.lua](../../tests/preservation.lua) | Prüfdatei: preservation.lua | [Notes](../../tests/.documented/preservation.lua_info) |
| [tests/python_help.py](../../tests/python_help.py) | Prüfdatei: python_help.py | [Notes](../../tests/.documented/python_help.py_info) |
| [tests/results/archive-verification.json](../../tests/results/archive-verification.json) | Nachweis des erneut gelesenen Sicherungs-ZIP: zwei Eingangspakete, 5.565 Originaldateien, Archivgröße und SHA-256. Der Vergleich prüft alle Originalinhalte, nicht nur Dateinamen. | [Notes](../../tests/results/.documented/archive-verification.json_info) |
| [tests/results/bootstrap-install.json](../../tests/results/bootstrap-install.json) | Prüfergebnis: bootstrap-install.json | [Notes](../../tests/results/.documented/bootstrap-install.json_info) |
| [tests/results/cheatsheet.json](../../tests/results/cheatsheet.json) | Prüfbericht des mitgelieferten Tastenatlas: Seiten, Einträge, Abdeckung und Links. | [Notes](../../tests/results/.documented/cheatsheet.json_info) |
| [tests/results/csharp-0.11.4.json](../../tests/results/csharp-0.11.4.json) | Echte C#-Installation und Sprachserverprüfung unter Neovim 0.11.4 | [Notes](../../tests/results/.documented/csharp-0.11.4.json_info) |
| [tests/results/csharp-0.12.6.json](../../tests/results/csharp-0.12.6.json) | Echte C#-Installation und Sprachserverprüfung unter Neovim 0.12.6 | [Notes](../../tests/results/.documented/csharp-0.12.6.json_info) |
| [tests/results/csharp-sdk8-counterexample.json](../../tests/results/csharp-sdk8-counterexample.json) | Gegenprobe des csharp-ls-SDK-Konflikts | [Notes](../../tests/results/.documented/csharp-sdk8-counterexample.json_info) |
| [tests/results/docpair-navigation-0.11.4.json](../../tests/results/docpair-navigation-0.11.4.json) | Ergebnis des Tests docpair-navigation-0.11.4. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/docpair-navigation-0.11.4.json_info) |
| [tests/results/docpair-navigation-0.12.6.json](../../tests/results/docpair-navigation-0.12.6.json) | Ergebnis des Tests docpair-navigation-0.12.6. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/docpair-navigation-0.12.6.json_info) |
| [tests/results/documentation-0.11.4.json](../../tests/results/documentation-0.11.4.json) | Ergebnis des Tests documentation-0.11.4. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/documentation-0.11.4.json_info) |
| [tests/results/documentation-0.12.6.json](../../tests/results/documentation-0.12.6.json) | Ergebnis des Tests documentation-0.12.6. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/documentation-0.12.6.json_info) |
| [tests/results/documentation-layout.json](../../tests/results/documentation-layout.json) | Nachweis der Dokumentationsumordnung und der unveränderten ausführbaren Konfiguration. | [Notes](../../tests/results/.documented/documentation-layout.json_info) |
| [tests/results/final-0.11.4.json](../../tests/results/final-0.11.4.json) | Prüfergebnis: final-0.11.4.json | [Notes](../../tests/results/.documented/final-0.11.4.json_info) |
| [tests/results/final-0.12.6.json](../../tests/results/final-0.12.6.json) | Prüfergebnis: final-0.12.6.json | [Notes](../../tests/results/.documented/final-0.12.6.json_info) |
| [tests/results/generator-fix-necessity.json](../../tests/results/generator-fix-necessity.json) | Beabsichtigte Gegenprobe zur Treesitter-Anpassung. passed=true bedeutet hier, dass ohne den Fix der erwartete --no-bindings-Fehler auftrat. expected_failure enthält den fehlgeschlagenen Originalablauf einschließlich Fehlermeldung; das ist ausdrücklich kein erfolgreicher Parserbau. | [Notes](../../tests/results/.documented/generator-fix-necessity.json_info) |
| [tests/results/help-0.11.4.json](../../tests/results/help-0.11.4.json) | Ergebnis des Tests help-0.11.4. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/help-0.11.4.json_info) |
| [tests/results/help-0.12.6.json](../../tests/results/help-0.12.6.json) | Ergebnis des Tests help-0.12.6. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/help-0.12.6.json_info) |
| [tests/results/parser-0.11.4.json](../../tests/results/parser-0.11.4.json) | Ergebnis des Tests parser-0.11.4. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/parser-0.11.4.json_info) |
| [tests/results/parser-0.12.6.json](../../tests/results/parser-0.12.6.json) | Ergebnis des Tests parser-0.12.6. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/parser-0.12.6.json_info) |
| [tests/results/personal_contract-0.11.4.json](../../tests/results/personal_contract-0.11.4.json) | Ergebnis des Tests personal_contract-0.11.4. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/personal_contract-0.11.4.json_info) |
| [tests/results/personal_contract-0.12.6.json](../../tests/results/personal_contract-0.12.6.json) | Ergebnis des Tests personal_contract-0.12.6. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/personal_contract-0.12.6.json_info) |
| [tests/results/plugin-management.json](../../tests/results/plugin-management.json) | Prüfergebnis: plugin-management.json | [Notes](../../tests/results/.documented/plugin-management.json_info) |
| [tests/results/plugin-revisions.json](../../tests/results/plugin-revisions.json) | Listet die echten Basiscommits aller 79 geprüften Plugins, ihren Lockfile-Vergleich, Quell-URLs und zusätzlich die lokalen Git-Abweichungen. matches=true bedeutet gleiche Basis, nicht zwingend unveränderten Pluginquelltext. | [Notes](../../tests/results/.documented/plugin-revisions.json_info) |
| [tests/results/preservation.json](../../tests/results/preservation.json) | Ergebnis des Tests preservation. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/preservation.json_info) |
| [tests/results/run-0.11.4.json](../../tests/results/run-0.11.4.json) | Ergebnis des Tests run-0.11.4. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/run-0.11.4.json_info) |
| [tests/results/run-0.12.6.json](../../tests/results/run-0.12.6.json) | Ergebnis des Tests run-0.12.6. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/run-0.12.6.json_info) |
| [tests/results/suite-summary.json](../../tests/results/suite-summary.json) | Zusammenstellung der 19 ausgeführten Testprozesse. exit_code=0 bedeutet Erfolg des jeweiligen Prozesses; seconds ist die Laufzeit. Die genannten Log-Dateien dienten dem Testlauf, während die zugehörigen JSON-Einzelberichte im Paket erhalten sind. | [Notes](../../tests/results/.documented/suite-summary.json_info) |
| [tests/results/syntax-0.11.4.json](../../tests/results/syntax-0.11.4.json) | Prüfergebnis: syntax-0.11.4.json | [Notes](../../tests/results/.documented/syntax-0.11.4.json_info) |
| [tests/results/syntax-0.12.6.json](../../tests/results/syntax-0.12.6.json) | Prüfergebnis: syntax-0.12.6.json | [Notes](../../tests/results/.documented/syntax-0.12.6.json_info) |
| [tests/results/tui-0.11.4.json](../../tests/results/tui-0.11.4.json) | Ergebnis des Tests tui-0.11.4. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/tui-0.11.4.json_info) |
| [tests/results/tui-0.12.6.json](../../tests/results/tui-0.12.6.json) | Ergebnis des Tests tui-0.12.6. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/tui-0.12.6.json_info) |
| [tests/results/which_key-0.11.4.json](../../tests/results/which_key-0.11.4.json) | Ergebnis des Tests which_key-0.11.4. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/which_key-0.11.4.json_info) |
| [tests/results/which_key-0.12.6.json](../../tests/results/which_key-0.12.6.json) | Ergebnis des Tests which_key-0.12.6. Die vorhandenen steps beziehungsweise checks nennen tatsächlich geprüfte Abläufe. messages, deprecations und editor_errors dokumentieren beobachtete Meldungen; overrides benennt ausdrücklich Ersetzungen oder fehlende Werkzeuge. Ein erfolgreicher Lauf beweist nur die hier aufgeführten Fälle und den angegebenen Versionsstand. | [Notes](../../tests/results/.documented/which_key-0.12.6.json_info) |
| [tests/results/zoxide-0.11.4.json](../../tests/results/zoxide-0.11.4.json) | Prüfergebnis: zoxide-0.11.4.json | [Notes](../../tests/results/.documented/zoxide-0.11.4.json_info) |
| [tests/results/zoxide-0.12.6.json](../../tests/results/zoxide-0.12.6.json) | Prüfergebnis: zoxide-0.12.6.json | [Notes](../../tests/results/.documented/zoxide-0.12.6.json_info) |
| [tests/run.py](../../tests/run.py) | Prüfdatei: run.py | [Notes](../../tests/.documented/run.py_info) |
| [tests/setup.norg](../../tests/setup.norg) | Erhaltene Neorg-Prüfnotiz mit Setup-Inhalt. | [Notes](../../tests/.documented/setup.norg_info) |
| [tests/support.py](../../tests/support.py) | Prüfdatei: support.py | [Notes](../../tests/.documented/support.py_info) |
| [tests/syntax_integration.py](../../tests/syntax_integration.py) | Syntax und inkrementelle Auswahl im vollständigen Setup | [Notes](../../tests/.documented/syntax_integration.py_info) |
| [tests/test.norg](../../tests/test.norg) | Erhaltene Neorg-Prüfnotiz für Bearbeitungs- und Darstellungsabläufe. | [Notes](../../tests/.documented/test.norg_info) |
| [tests/treesitter.lua](../../tests/treesitter.lua) | Prüfdatei: treesitter.lua | [Notes](../../tests/.documented/treesitter.lua_info) |
| [tests/tui.py](../../tests/tui.py) | Prüfdatei: tui.py | [Notes](../../tests/.documented/tui.py_info) |
| [tests/which_key.py](../../tests/which_key.py) | Prüfdatei: which_key.py | [Notes](../../tests/.documented/which_key.py_info) |
| [tools/check-plugins.sh](../../tools/check-plugins.sh) | Quellenübersicht ohne Editorstart | [Notes](../../tools/.documented/check-plugins.sh_info) |
| [vimphony.png](../../vimphony.png) | Das unveränderte Vimphony-Root-Bild für README und Startnotiz. | [Notes](../../.documented/vimphony.png_info) |
