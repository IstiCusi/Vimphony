# Änderungen des abschließenden Cleanup

Die vorhandenen Funktionen bleiben der Maßstab. Es wurde kein Plugin allein
wegen einer kurzen Konfiguration oder eines seltenen Anwendungsfalls entfernt.

| Änderung | Grund und erhaltenes Verhalten |
| --- | --- |
| Ausführliche hinzugefügte Erklärungen aus 80 Quell-/Testdateien entfernt | Deutsche Texte liegen nun ausschließlich in den passenden `.documented/*_info`; ursprüngliche kurze Kommentare und Trenner bleiben |
| Space pp nutzt `config.docpair.open` | Vorhandene externe Notiz direkt öffnen; ohne Notiz bisherige Textansicht |
| Docpair 31ab5f4ec31e | Veröffentlichte Verweisnavigation, History und Oil-Integration über Lazy |
| Zoxide aus IstiCusi/nvim-zoxide, 643e51c8c41c | Veröffentlichter Fix verschiebt vollständige Prozess-Callbacks aus dem Fast-Event-Kontext |
| Treesitter offizieller master, cf12346a3414 | Keine Änderung am Fremd-Repository; Generatoroption bleibt in der eigenen Konfiguration |
| Persönliche Diagnostik-Implementierung nach config.diagnostics verschoben | Space nd, vier Ex-Befehle, acht Plug-Ziele, Symbole und bisheriger AUS-Startzustand erhalten; alter Lua-Modulname bleibt Alias |
| `lua/plugins/togglediag.lua` wird nicht mehr geladen | Seine Funktion ist in der eigenen Konfiguration übernommen; alte Quelle und Lizenz bleiben gesichert |
| Keine Plugin-Checkouts im Liefer-ZIP | Frische Installation aus veröffentlichten Quellen, keine blockierenden lokalen Diffs |
| Lockdatei auf veröffentlichte Fix-Commits gesetzt | Exakte getestete Pluginrevisionen wiederherstellbar |

Bereits im vorherigen Cleanup erhalten: Amiga-/NDK-/Oscar64-Pfade, Clective,
Space GG, Ko/Kw, Kommentare im bisherigen Stil, Which-Key-Symbole, persönliche
Farben und Notizpfade, Scratch, Druck, beide Dateibrowser, Debugger und Sitzungen.
Die Korrekturen für .NET 8 bleiben: csharp-ls 0.16.0 und OmniSharp 1.39.15.

Ein Bytecodevergleich prüft unverändert gebliebene Lua-Dateien gegen den vorherigen
Stand im inneren ZIP. Bewusste Änderungen an Einstieg, Docpair-Aufruf,
Pluginquellen, Diagnostik und Healthcheck stehen im Test separat. Der zentrale
Erhaltungstest prüft 149 ursprüngliche Tasten-/Modus-/Kontextdefinitionen.
Konkrete Testergebnisse und Grenzen stehen in [VALIDATION.md](VALIDATION.md).

Der archivierte Originalupload und das frühere Cleanup bleiben vollständig im
zweiten ZIP im nvim-Root. Es findet kein erneutes Überschreiben persönlicher
SDKs oder Verschieben von Installationen außerhalb des nvim-Verzeichnisses statt.
