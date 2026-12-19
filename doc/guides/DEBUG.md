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
| Weiter bis Projektcode | Space Gp oder ⇥ Projekt | Schreitet im Projekt einmal weiter oder kehrt aus Bibliotheksaufrufen zum eigenen Aufrufer zurück. |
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

## Schaltflächen und Farben

Die Leiste enthält in dieser Reihenfolge: **▶ / Ⅱ** Start/Fortsetzen/Pause,
**↓** Hineinschreiten, **↷** nächste Zeile, **↑** aus der Funktion heraus,
**⇥ Projekt** weiter bis Projektcode, **↶** Rückwärtsschritt, **↻** Neustart,
**■** Beenden und **×** Verbindung trennen. Das Trennen ist kein bloßes
Ausblenden; dafür dient Space GU. Ob ein getrenntes Programm weiterläuft,
hängt von Adapter und Startart ab.

Bedienbare Stop- und Trennaktionen sind **rot**, andere aktive Aktionen in der
Warnfarbe des Themes (bei Gruber gelb). **Grau bedeutet nicht verfügbar**;
ein Klick führt dann keinen Befehl aus. Rückwärtsschritte werden nur angeboten,
wenn die angehaltene Sitzung `supportsStepBack` meldet. Entscheidend ist die
Fähigkeit des Debug-Adapters, nicht die Compiler-Version. Während das Programm
läuft oder ein Schritt noch bearbeitet wird, sind die Schrittknöpfe grau.

## Weiter bis zum eigenen Code

**⇥ Projekt / Space Gp** verwendet den wirklichen Stack des angehaltenen Threads.
Im Projekt führt es einen normalen Schritt über die aktuelle Zeile aus. In einer
Bibliothek kehrt es so lange aus Funktionen zurück, bis wieder eine eigene
Quellzeile erreicht ist. Ein neuer Haltepunkt, ein Fehler oder ein Threadwechsel
unterbricht die Folge. Stop beendet sie; eine manuelle Aktion ersetzt sie.
Benutzer-Haltepunkte werden dabei weder gelöscht noch vorübergehend ersetzt.

Bei Zigphony gilt dessen Projektordner. Sonst wird der Projektordner anhand von
`build.zig`, `.git`, `CMakeLists.txt`, `Cargo.toml` oder `pyproject.toml` ermittelt;
ohne Marker gilt das konfigurierte `cwd`. Cache- und Installationsdateien aus
`.zig-cache` und `zig-out` zählen nicht als eigener Code. Relative Quellpfade
werden gegen das Arbeitsverzeichnis der Sitzung aufgelöst, symbolische Links
gegen ihre tatsächlichen Ziele geprüft.

Ohne eigenen Aufrufer im Stack bleibt das Programm angehalten. Die Aktion läuft
nicht blind durch den Programmstart oder das Programmende. Sie ist auf 32
Rückkehrschritte und zehn Sekunden begrenzt; ein noch laufender Schritt erhält
danach eine Pause-Anforderung. Das ist ein echter Ausführungsschritt, kein
Wechsel auf einen älteren Stackeintrag.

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

Vimphony merkt sich auch den ursprünglichen Baum der normalen Fenster mit ihren
Breiten und Höhen. Nach dem Schließen der Debug-Panels werden diese Größen
wiederhergestellt. Beim Ausblenden der GUI werden die Größen ebenfalls
zurückgestellt; die aktuell angehaltene Quellstelle bleibt sichtbar. Schwebende
Werkzeugleisten werden nicht als zusätzliche Quellfenster behandelt. Auch ein
vom Inspector für die kompakte Ansicht neu angelegtes Detailfenster erhält
seine zuvor eingestellte Größe zurück.

Das Wiederherstellen verändert keine Pufferinhalte. Bewusst neu angelegte oder
geschlossene Arbeitsfenster werden nicht entfernt oder rekonstruiert; wenn der
ursprüngliche Fensterbaum nicht mehr besteht, wird keine alte Aufteilung
erzwungen. Eine Größenänderung des Terminals kann die erreichbaren Maße begrenzen.

Ein inzwischen geänderter fremder Puffer wird nicht ersetzt. Ein absichtlich
gelöschter Ausgangspuffer wird nicht neu erzeugt. Endet die Sitzung im Hintergrund,
bleibt der aktuell benutzte Tab aktiv. Diese Regeln gehören zu Vimphony und
benötigen kein Zigphony-Plugin.

Auch die Debug-Panels im ursprünglichen Tab werden beim Hintergrundende
geschlossen. Eine inzwischen in einem anderen Tab gestartete Sitzung behält
ihre Oberfläche. Mit Zigphony 0.2.2 bleibt beim Aus- und Einklappen des Inspectors
die Höhe von Quelltext und Debug-Konsole erhalten; der Inspector öffnet sich
neben dem Code oberhalb der Konsole.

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

Der Größenfix arbeitet mit Zigphony **0.1.0-dev.6.7** zusammen. Der Inspector
übernimmt beim Debuggen die von Vimphony gespeicherte Breite und überschreibt
beim Ende nicht mehr die gemeinsame Fensterwiederherstellung. Daher gehören zu
diesem Fix der reine Vimphony-Patch und die aktualisierte Zigphony-Version.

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


### Eindeutige Debug-Konsole

Der Fix für `Invalid buffer id: -1` verwendet die tatsächliche Konsolen-ID aus `dap.repl.open()` statt einer mehrdeutigen Namenssuche. Alte ähnlich benannte Buffer müssen dafür nicht gelöscht werden. Wiederholtes Ein-/Ausblenden, ein weiterer Debug-Start sowie eine gelöschte oder entladene Konsole behalten die sechs vorgesehenen DAP-Fenster. Die Bedienung, Quellenrückkehr, Fensterproportionen und fähigkeitsabhängigen Symbole bleiben erhalten.

`tests/debug_repl.lua` prüft dies mit den wirklichen gepinnten DAP-Modulen. Der Bericht `tests/results/debug-repl.json` ergänzt echte GDB/MI-Bedienläufe: kleines Zig-Projekt, Raylib-Modell ohne Grafikfenster und Vimphony ohne Zigphony. Native Prozessverfolgung ist in der Prüfumgebung gesperrt; der echte Debugger steuert die Programme über QEMU/TCP. Ein Raylib-Grafikfenster und die anderen Adapter wurden für diesen Fix nicht erneut geprüft.


### Variablen, Pointer und Werte ändern

An einer Codezeile anhalten. In DAP Scopes unter Locals einen Eintrag mit Enter aufklappen. Den Cursor im **Normalmodus** auf die gewünschte Wertzeile setzen; eine visuelle Auswahl mit v ist nicht nötig. e öffnet eine benannte Eingabe mit dem bisherigen Wert. Enter übernimmt, Esc verwirft ohne Schreibauftrag. Die Cursor-Spalte innerhalb der Zeile ist dafür unerheblich.

Im Raylib-Beispiel ist world → ball → velocity → x ein geeignetes veränderbares Feld. Beim nächsten Fortsetzen verwendet das Programm den neuen Geschwindigkeitswert. Auch ein aufgeklappter Pointerwert und die Adresse eines Pointers können geändert werden, soweit der konkrete Adapter und Speicher das erlauben. Die Prozessänderung ersetzt keinen Quelltext und wird nicht als Projekteinstellung gespeichert.

Grau mit **[nur lesen]**, **[nicht verfügbar]** oder **[nicht angehalten]** bedeutet: Der Adapter meldet dieses Feld ausdrücklich als readOnly, der Wert ist nicht verfügbar, das Programm ist nicht angehalten oder die nötige Schreibfähigkeit fehlt. Das Wort const in einem zusammengesetzten Typnamen genügt nicht; ein konstanter Pointer-Zieltyp macht nicht zwingend die Pointeradresse unveränderbar. Auch ein Quelltext-const kann im Debugger beschreibbaren Speicher besitzen.

Nicht alle Adapter liefern die Änderbarkeit jedes Felds vorab. Bei einer erst beim Schreiben erkannten Ablehnung bleibt der alte Wert bestehen, und der tatsächliche Grund erscheint direkt an der betreffenden Zeile. Eine falsche Zahl oder ein unbekannter Ausdruck erzeugt kein dauerhaftes Schreibverbot. Bereits berechnete abhängige Variablen werden durch eine Speicheränderung nicht rückwirkend neu berechnet.

Die Eingabe ist an Sitzung, Frame und Halt gebunden. Nach einem Wechsel wird eine noch offene Eingabe verworfen. GDB erhält für bool-Werte true/false intern 1/0. Nach Erfolg werden Variablen und Watches aktualisiert. Lange Zeilen brechen innerhalb der Debug-Fenster um; ein Pointer blendet keine randlose Zeile über den Nachbarfenstern ein.

Die Kontrollfälle und wirklichen GDB-Bedienläufe stehen in tests/results/debug-variables.json. Die native Prozessverfolgung war in der Prüfumgebung gesperrt; die wirklichen Programme wurden über QEMU/TCP gesteuert. Ein Grafikfenster und andere Adapter wurden dafür nicht erneut gestartet.
