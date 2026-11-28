# Prüfung des finalen Cleanup – 22. November 2026

## Ergänzung: gemeinsame Dokumentationsstruktur und Cheatsheet

Für diese erneute Ausgabe wurden ausschließlich Dokumentation und ihre Verweise
geordnet. Die Neovim-Hilfe bleibt unter `doc/`, Anleitungen liegen unter
`doc/guides/`, das 49-seitige Cheatsheet unter `doc/pdf/` und Prüfberichte unter
`tests/results/`. Die doppelte und dreifache Docpair-Erklärung in der Hilfe wurde
auf einen Absatz reduziert. Die bisherigen Dateien und das Originalarchiv sind
vollständig erhalten; das aktive Verzeichnis `docs/` wird nicht mehr benötigt.

Erneut bestanden haben die Dokumentations- und Hilfeabläufe unter **0.11.4 und
0.12.6**: F1 in Normal-/Insert-/Visual-Modus, K und kontextbezogene Hilfe sowie
Docpair-Notizen für elf tatsächliche Dateien einschließlich verschobener
Anleitungen und Prüfberichte. Alle lokalen Markdown-Verweise wurden auf
existierende Ziele geprüft. Der Vergleich mit dem Paket vor dieser Umordnung
bestätigt identischen ausführbaren Lua-Code; lediglich zwei Kommentare nennen
die neuen Dokumentationspfade. `lazy-lock.json` blieb bytegleich.

Das PDF wurde mit 49 Seiten, 753 erläuterten Einträgen, allen 144 erfassten
zentralen Tastentabelleneinträgen und 161 PDF-Links geprüft. Die geänderte
Quellenseite wurde neu gerendert und visuell kontrolliert.
[Umordnungsnachweis](../../tests/results/documentation-layout.json),
[PDF-Prüfung](../../tests/results/cheatsheet.json).

Die folgenden Ergebnisse stammen aus dem vorherigen vollständigen Cleanup-Lauf.
Die externen Installations- und Parser-Builds wurden für die reine
Dokumentationsumordnung nicht erneut ausgeführt. Historische Prüfberichte
behalten ihre damals protokollierten Testpfade.

## Vollständiger Cleanup-Lauf vor der Dokumentationsumordnung

**Zielversion: Neovim 0.11.4.** Die zusätzlichen Läufe unter 0.12.6 prüfen konkrete
Abläufe, ersetzen aber nicht die Versionsfreigaben der Plugins. Verwendet wurden
die tatsächlichen Binärdateien beider Versionen, clangd 20.1.8 und die veröffentlichten
Commits aus lazy-lock.json. Kein lokal verändertes Drittanbieter-Plugin ist dafür nötig.

| Erneut ausgeführte Prüfung | 0.11.4 | 0.12.6 |
| --- | --- | --- |
| Start, Fenster/Puffer, LSP-Anhängen/Abhängen, Dateitypwechsel | bestanden | bestanden |
| Persönliche SDK-Profile, Space GG/Undo/Register, Ko/Kw, :WA | bestanden | bestanden |
| K/F1, Python-Hilfe, venv-Auswahl und verspätete Antworten | bestanden | bestanden |
| Terminal-PTY mit echten Tastenfolgen und verzögertem Leader | bestanden | bestanden |
| Sichtbarer Which-Key-Popupinhalt einschließlich Symbole | bestanden | bestanden |
| Docpair-Verweise, History, Oil und beide Leader-Menüs | bestanden | bestanden |
| 149 ursprüngliche Tasten-/Modus-/Kontextdefinitionen | erhalten | erhalten |
| Neue externe Notes, Wiederöffnen, Querverweis, Quelle bleibt unverändert | bestanden | bestanden |
| Space nd, vier Diagnostikbefehle, acht Plug-Ziele, Symbole und gespeicherte Daten | bestanden | bestanden |
| Zoxide-Fork mit realen Plenary-Prozessen und Telescope-Picker | 30 Prüfungen bestanden | 30 Prüfungen bestanden |
| C/Lua/Zig/Markdown/Neorg-Syntax, Neorg-Aufgabe, inkrementelle Auswahl | funktional bestanden; Deprecation unten | funktional bestanden; Deprecation unten |
| Echte LaTeX-Erzeugung mit Tree-sitter-CLI 0.26.3, Kompilieren und Laden | funktional bestanden; Deprecation unten | funktional bestanden; Deprecation unten |
| C#-Pakete frisch durch Mason installiert und beide Programme gestartet | bestanden | bestanden |
| Echter csharp_ls: Attach, Definitionssprung, Symbole, Completion | bestanden | bestanden |

Die Hauptsuite umfasst 19 Prozesse, alle mit Exitcode 0. Sie prüft die konkreten
Start-, Bearbeitungs-, Hilfe- und Navigationsabläufe auch auf Warnungen und veraltete
API-Aufrufe. Hinzu kommen die getrennten Notiz-, Diagnostik-, Syntax-, Parser-,
C#- und Git-Verwaltungstests. Der Python-Helfertest umfasst elf Resolverfälle.
Die JSON-Dateien in `tests/results/` enthalten die jeweiligen Einzelbefunde.

## Saubere Pluginverwaltung

In einem leeren temporären Verzeichnis hat reales Lazy **77 entfernte Repositories
frisch geklont**, auf die Lockdatei-Commits gesetzt und danach die veröffentlichten
Docpair-, Zoxide- und Treesitter-Quellen regulär aktualisiert. Restore hat alle
Lockdatei-Commits wiederhergestellt; keine Lazy-Aufgabe ist fehlgeschlagen.
Mit Lazy selbst wurden 78 festgelegte Revisionen abgeglichen. Keine versionierte
Plugin-Datei ist lokal verändert. Sechs Plugins erzeugen durch Lazy unversionierte
`doc/tags`; diese normalen Hilfsdateien sind im Ergebnis gesondert ausgewiesen.

Der Git-Verwaltungstest führt keine Plugin-Konfigurationen oder Buildhooks aus.
Die Laufzeitsuiten verwenden die realen Plugins und vorhandene Buildprodukte;
Parser- und C#-Installationen werden separat tatsächlich gebaut/installiert.
Der zusätzliche Bootstrap-Test klont Lazy mit dem echten config.lazy-Modul und
prüft, dass dessen erste Installation exakt die gesperrte Revision erhält.

## Externe Dokumentation und Funktionserhalt

Die hinzugefügten ausführlichen deutschen Kommentarblöcke sind aus 80 Quell- und
Testdateien entfernt. Ihre Erklärungen einschließlich der Funktionsbeschreibungen
stehen in `.documented/<Dateiname>_info`. Vorhandene kurze Kommentare, Trenner und
Which-Key-Symbole bleiben erhalten. Space pp öffnet eine vorhandene Notiz direkt,
auch beim erneuten Aufrufen einer bereits von Docpair bekannten Datei.

66 eigene Lua-Dateien behalten identischen ausführbaren Bytecode gegenüber dem
vorherigen Cleanup im Sicherungs-ZIP. Absichtliche Änderungen an init/keymaps,
Lazy-Bootstrap, Pluginquellen, C#-Versionen, Healthcheck und den neuen eigenen
Hilfsmodulen sind in documentation-*.json ausdrücklich von diesem Vergleich
ausgenommen. Sie werden durch die Verhaltenstests geprüft. Die ursprünglichen
149 Tasten-/Modus-/Kontextdefinitionen bleiben zusätzlich separat geprüft.

Das innere ZIP enthält 5.565 Originaldateien aus beiden Eingangspaketen. Sein
SHA-256 bleibt `9970d9481afb320cf1309be874cfc519b27e0990ac4107b0a1f71cb8e20bad16`.
Damit bleibt die bereits anhand sämtlicher Größen und Dateihashes geprüfte
Originalsicherung unverändert. Das finale äußere Paket wird zusätzlich auf
Vollständigkeit, Dateihashes und ZIP-Integrität geprüft.

## Verbleibende Upstream-Befunde

**Dieser Stand wird nicht als vollständig frei von Deprecated-Aufrufen ausgegeben.**
Der unveränderte offizielle Treesitter-master verwendet bei Parserinstallation
noch `vim.validate` in seiner alten Tabellenform. Der Parser-Build funktioniert;
`deprecation_free` steht im Bericht ausdrücklich auf false. Der Test erlaubt mit
`--allow-known-deprecation` nur diesen Aufruf aus install.lua beim festgelegten
Commit; weitere Deprecated-Aufrufe bleiben Fehler. Ohne die ausdrückliche Option
ist der Test weiterhin streng.

Beim Öffnen einer Zig-Datei ruft das unveränderte zig-tools.nvim ebenfalls die
alte vim.validate-Form auf. Die Syntax-Integration zeichnet den Aufruf samt Trace
auf und unterscheidet funktionalen Erfolg von Deprecation-Freiheit. Warnungen
werden in der produktiven Konfiguration weder gefiltert noch global umgeleitet.

Treesitter-master unterstützt laut seinem README Neovim 0.10/0.11 und CLI bis
0.25.x; 0.12 ist dort nicht unterstützt. Die beobachteten erfolgreichen Läufe unter
0.12.6 und CLI 0.26.3 sind begrenzte Kompatibilitätstests. Sie rechtfertigen keine
pauschale Zusage für alle Sprachen oder zukünftige Versionen.

## C# nach deinem Fehlerprotokoll

Beide Versionen wurden erneut mit **SDK 8.0.407 / Runtime 8.0.14 auf Linux x64**
geprüft. Mason installierte csharp-ls 0.16.0 und OmniSharp 1.39.15 frisch; beide
Programme starten. Der aktive csharp_ls löst Definitionen zwischen zwei Dateien,
Dokument-Symbole und Member-Completion in einem echten net8.0-Projekt auf.
OmniSharp bleibt wie vorher installiert, wird aber nicht als zweiter LSP aktiviert.
Seine LSP-Funktionen sind deshalb nicht zusätzlich geprüft.

Mason protokolliert in seiner gesperrten Revision die fehlende NuGet-Funktion
get_versions. Die explizite Installation läuft trotzdem erfolgreich. Weitere
optionale Metadatenprobleme stehen unverändert in mason_log_notes des jeweiligen
Berichts. Diese internen Loghinweise sind keine pauschal warnungsfreie Installation.
Die frühere Gegenprobe mit csharp-ls 0.24.0 auf .NET 8 bleibt als historischer
Nachweis der DotnetToolSettings.xml-Meldung erhalten. Snap-Paketierung und Pop!_OS
werden durch diese Linux-Tests nicht nachgebildet.

## Testgrenzen

Die allgemeinen Verhaltenstests verwenden echte Neovim-Fenster beziehungsweise
eine Terminal-PTY und einen echten clangd. Andere Serverfähigkeiten werden teils
mit einem ausdrücklich ausgewiesenen LSP-Prozess simuliert. Während dieser Tests
sind Downloads aus; gesonderte Installationsläufe haben echten Netzwerkzugriff.
Die Testzwischenablage ersetzt OSC52, damit Registerinhalte überprüfbar sind.

Nicht auf deinem Rechner geprüft sind Drucker, Kitty-Bildausgabe, Copilot-Anmeldung
und Remote-Dienst, Amiga-/C64-SDKs, KickAss/Emulator, persönliche Debuggerpfade und
alle weiteren konfigurierten Language Server. Druck, man-Aufruf und Copilot-
Schnittstellen sind an dokumentierten Grenzen simuliert. Fehlende Testhost-Linter
stehen in den Berichten. Zoxide verwendet echte Prozess-Callbacks und Telescope,
aber eine deterministische CLI-Testdatei statt deiner Zoxide-Datenbank.

Eine künftige Neovim-/Pluginversion ist erst nach einem neuen Prüflauf abgedeckt.
Für die reale Installation bleiben `:checkhealth phonon` und `:messages` die
Prüfung deiner persönlichen Voraussetzungen.
