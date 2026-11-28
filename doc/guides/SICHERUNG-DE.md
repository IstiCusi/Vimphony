# Sicherungen und historische Vergleiche

## Stand des Git-Repositories

Das inaktive ZIP `NICHT-AKTIV-Originale-und-Altstaende-2026-11-22.zip` ist nicht
Teil dieses Repositories. Es bleibt unverändert im ursprünglichen Upload
`Vimphony-nvim.tar.gz` und wird von der normalen Konfiguration nicht benötigt.

`tests/documentation.py` verwendet dieses ZIP für seinen historischen
Bytecodevergleich. Für genau diesen Vergleich das Archiv zusätzlich lokal im
Konfigurationsroot bereitstellen; `.gitignore` hält es weiterhin aus Git heraus.
Die übrigen Voraussetzungen des Tests stehen in `tests/README.md`.

## Historische Zuordnung vom 22. November 2026

Im damaligen nvim-Cleanup lag
`NICHT-AKTIV-Originale-und-Altstaende-2026-11-22.zip`.
Es enthält **beide Eingangspakete vollständig**, nicht nur eine Auswahl gelöschter
Dateien. Unter original-upload steht der Originalupload, unter
vorheriges-cleanup/nvim das frühere Cleanup. So bleibt auch zu jeder heute
bearbeiteten Datei deren unveränderter vorheriger Inhalt erhalten. Das interne
MANIFEST.json nennt Größe und SHA-256 jeder Originaldatei. Die Prüfung des fertigen
Archivs ist unter tests/results/archive-verification.json dokumentiert.

| Inhalt | Aktiver Zustand / Fundstelle |
| --- | --- |
| Syncthing-Versionen, Konfliktkopien und alte Editor-Sicherungen | Nur im Archiv, Originalpfade bleiben erkennbar |
| Alte Docpair-Stände, altes Clective-Verzeichnis, doppelte Plugin-Konfigurationen | Vollständig im Originalbereich des Archivs |
| Unbenutzte KickNvim- und Ziggate-Kopien | Archiv; kein zweiter aktiver Pluginpfad |
| Früherer vendor/nvim-treesitter und lokale Docpair-/Zoxide-/Diagnostik-Kopien | Alter Ort im Archiv; Docpair/Zoxide veröffentlicht, Treesitter unverändert offiziell, Diagnostik in config.diagnostics |
| llvm.sh und zshtheme.sh | Archiv; externe Toolchain-/Shell-Einrichtung gehört nicht zum Editorstart |
| Plugin-Übersichts-PDF, dim.lua, fzf-lua.lua, keymap-reference.lua, PyQt-Notizen | Archiv; nicht referenzierte Entwürfe beziehungsweise Begleitmaterial |
| convert_vimwiki_nvorg.lua | Original im Archiv als manuell ausführbarer Konvertierungsversuch; wird nicht beim Start aufgerufen |
| lua/modules/zigshortucts.lua | Nur auskommentierter Entwurf, vollständig im Archiv |
| checkplugins.sh | Als tools/check-plugins.sh behalten und unabhängig vom aktuellen Arbeitsverzeichnis gemacht |
| scripts/python-help.py | Aktiv behalten, weil config.help ihn aufruft |
| SCRATCH.md | Persönlicher Originalinhalt aktiv wieder enthalten; unveränderte Originalfassung zusätzlich im Archiv |
| Frühere Notizen lua/.documented/functions.lua_info und options.lua_info | Im Archiv bytegleich erhalten; die aktiven Erklärungen gehören zu den heutigen Quelldateien |
| Alte Testergebnisse | Archiv; aktuelle Ergebnisse werden neu geschrieben und mit ihren Grenzen benannt |

Die Sicherung wird von Neovim nicht ausgeführt. Zum Nachsehen außerhalb des aktiven
Konfigurationsordners entpacken. Es wurden keine späteren, ausschließlich auf
deinem Rechner vorhandenen Änderungen erfasst; deshalb ist dessen bestehender
Ordner beim Austausch ebenfalls aufzubewahren. Die fehlenden installations aus
dem damaligen Upload können nicht rückwirkend aus diesem Archiv rekonstruiert
werden. SDKs und andere Programme außerhalb der beiden Eingangspakete wurden
weder entfernt noch verändert.
