# Debugger bedienen

Vimphony bündelt die Tasten unter Space G und die Knöpfe von nvim-dap-ui in
`lua/config/debug_controls.lua`. Die Programmkonfigurationen und Adapterpfade
stehen weiterhin in `lua/plugins/nvim-dap.lua`.

| Aktion | Taste | Wirkung |
|---|---|---|
| Start / Fortsetzen / Anhalten | Space Gc oder Play | Startet ohne Sitzung die eingerichtete Konfiguration; setzt eine angehaltene Sitzung fort; hält ein laufendes Programm an. |
| Haltepunkt | Space Gb | Schaltet den Haltepunkt an der Cursorzeile um. |
| Nächste Zeile | Space Go | Führt die aktuelle Zeile aus und bleibt in derselben Funktion. |
| In Funktion hinein | Space Gi | Folgt dem nächsten Funktionsaufruf. |
| Aus Funktion heraus | Space GO | Läuft bis zum Aufrufer oder einem früher erreichten Haltepunkt. |
| Beenden | Space Gq oder Stop | Beendet die Sitzung; mit Zigphony auch deren Startvorbereitung. |
| Fenster zeigen | Space Gu | Zeigt die vorhandene Debug-Ansicht; aus einem anderen Tab führt die Taste zum Tab dieser Sitzung. |
| Fenster ausblenden | Space GU | Blendet die Debug-Fenster aus und lässt die Sitzung bestehen. |
| Neu starten | Neustartknopf | Mit Zigphony: alte Sitzung beenden, neu bauen, dasselbe Programm mit demselben Adapter starten. Sonst: die manuell eingerichtete DAP-Konfiguration neu starten. |

Die Fenster lassen sich auch ohne laufende Sitzung zeigen und ausblenden.
Play in einer inaktiven Debug-Oberfläche verwendet die sichtbare Quelldatei
mit eingerichteter Debug-Konfiguration als Startkontext.

Ein Schritt startet kein Programm. Solange ein Debug-Befehl noch bearbeitet wird,
werden weitere widersprechende Befehle mit einem kurzen Hinweis abgewiesen.
Nicht unterstütztes Rückwärtsschreiten wird nicht an den Adapter gesendet.
Space GG behält seine bisherige Funktion; es gehört nicht zu diesen Debug-Aktionen.

## Fenster und Quellen

Die sechs üblichen Elemente sind Variablen, Haltepunkte, Stack, Watches,
Debugger-REPL und Programmkonsole. REPL und Konsole haben unterschiedliche Aufgaben.
Wiederholtes Zeigen erzeugt innerhalb einer Registerkarte keine doppelten Elemente.
Ein Schritt aus der Konsole aktualisiert das vorhandene Codefenster und behält
den Fokus in der Konsole. Geschützte Inspectorfenster und ungespeicherte fremde
Puffer werden nicht ersetzt. Erst wenn kein geeignetes Codefenster existiert,
wird eines angelegt. Die Ausführungszeile hat einen Pfeil und eine Zeilenhervorhebung. Während einer
Sitzung bietet das übliche Gutter zwei Spalten für Pfeil und Haltepunkt und
wird anschließend wiederhergestellt;
Haltepunkte verwenden die Fehlerfarbe des aktiven Themes. Eigene DAP-Markierungen
und ausdrücklich eingerichtete DAP-Fensterregeln werden beibehalten.

## Zur Quelldatei zurückkehren

Beim Anlegen einer Debug-Sitzung merkt sich Vimphony das ursprüngliche Codefenster,
den Puffer, die Cursorposition und den sichtbaren Ausschnitt. Nach dem Ende der
letzten Sitzung führt **Stop (■)** beziehungsweise **Space Gq** dorthin zurück.
Das gilt auch nach einem Sprung in Bibliothekscode wie Zigs `start.zig` und beim
normalen Programmende. Verspätete Quellstellen einer geschlossenen Sitzung dürfen
die wiederhergestellte Ansicht nicht erneut ersetzen.

**Space GU** blendet nur die Debug-Fenster aus und stellt die Quellansicht noch
nicht zurück. Wird danach gestoppt, folgt die Rückkehr auch bei verborgener GUI.
Bei mehreren Sitzungen wird erst nach der letzten Sitzung zurückgestellt.

Ein inzwischen geänderter fremder Puffer wird nicht ersetzt. Ein absichtlich
gelöschter Ausgangspuffer wird nicht neu erzeugt. Endet die Sitzung im Hintergrund,
bleibt der aktuell benutzte Tab aktiv. Diese Regeln gehören zu Vimphony und
benötigen kein Zigphony-Plugin.

## Mit Zigphony

D gilt nur im Zigphony-Inspector; im Quelltext bleibt D der normale Vim-Befehl.
Ein Zigphony-Start behält den Fokus im Inspector, wenn der gemeinsame
Quelltext-Controller aktiv ist. Wiederholtes D bleibt dadurch eine Debug-Aktion.
D im Inspector und Space Gc beziehungsweise Play verwenden dieselbe
laufende Sitzung. Ein neuer Projektstart baut und prüft zuerst das Programm.
Ohne Haltepunkte im Projekt folgt ein einmaliger Halt in Zig-main; mit Haltepunkten
läuft es bis zum ersten erreichbaren Treffer. Bei mehreren Programmen oder
vorhandenen Zig-Launch-Konfigurationen folgt eine Auswahl. Ein Neustart behält
Programm und Adapter und baut aus dem aktuellen gespeicherten Quellstand neu.
Projekt-/Profilwechsel und ungespeicherte Dateien verhindern einen überraschenden
Neustart. Ausblenden während der Vorbereitung wird auch nach der Initialisierung
respektiert. Das Ende der letzten Sitzung schließt deren Debug-Fenster.

## Ohne Zigphony

Space Gc und Play verwenden die vorhandenen nvim-dap-Konfigurationen. Das dort
konfigurierte Programm wird gestartet; es gibt keinen zusätzlichen Projektbuild.
Die Start-Haltepolitik bleibt Teil dieser Konfiguration. Alle Schritt-, Stopp-
und Fensteraktionen verhalten sich gleich. Zigphony wird dafür nicht benötigt.

## Adapter und Voraussetzungen

Vimphony installiert keinen Debugger. Der Adapter muss vorhanden und sein Pfad
korrekt eingetragen sein. OpenDebugAD7/MI, GDB-DAP, LLDB-DAP und CodeLLDB besitzen
verschiedene Launch-Felder; eine MI-Konfiguration darf nicht unverändert als
GDB-DAP- oder LLDB-Konfiguration verwendet werden. Zigphony übernimmt vorhandene
statische Launch-Konfigurationen und übersetzt nur den geprüften Startkontext.
Eine Backendauswahl verändert keine Breakpoints oder globalen Tastenzuordnungen.

Der bestehende GDB-Terminalhelfer bleibt erhalten. Er trennt den Prozessstart vom
Programmterminal und verhindert die bisherige controlling-terminal-Warnung.
Python 3 wird dafür benötigt. Eine GDB-Konfiguration ohne diesen Helfer oder eine
andere Terminalart ist davon nicht abgedeckt.

Quelltextschritte erfordern zum Programm passende Debug-Informationen. Für Zig
0.17.1 ist bei Problemen die LLVM-Erzeugung (`.use_llvm = true`) im jeweiligen
Compile-Schritt zu prüfen. Ein Adapter kann Symbole finden und dennoch keine
Quellzeilen lesen. Eine fehlende Quellstelle wird deshalb ausdrücklich erklärt.

## Zusammenspiel mit der Arbeitsfläche

Debug-Tasten stehen während einer Sitzung auch in neu angelegten, noch leeren Puffern zur Verfügung. Nach dem Schließen eines DocPair-Quellfensters legt der nächste Quellschritt ein neues Codefenster zwischen den Werkzeugbereichen an.

Space mm maximiert das aktuelle Fenster; dieselbe Taste stellt die Ansicht auch dann wieder her, wenn ein Plugin zwischenzeitlich Größen angepasst hat. Beim Schließen des Dateibaums werden die vorherigen Proportionen wiederhergestellt, solange keine weiteren Fenster angelegt oder geschlossen wurden.

Gespeicherte Arbeitsflächen enthalten die Dateien und Tabs. Leere Werkzeugfenster werden neu von ihrem Plugin aufgebaut; eine alte Debug-Sitzung wird nicht wiederhergestellt. Die bisherige Option zum Speichern unbenannter Leerfenster ist dafür entfernt.
