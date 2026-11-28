# Vimphony als Git-Repository

Remote: `https://github.com/IstiCusi/Vimphony.git`. Der vorbereitete Checkout
verwendet den Branch **main** und enthält einen ersten Commit. Es wurde nichts
nach GitHub gepusht.

## Ersten Stand veröffentlichen

Das bereitgestellte Git-Archiv entpacken. Im enthaltenen Repository:

```bash
cd Vimphony
git status
git remote -v
git push -u origin main
```

Das `.git`-Verzeichnis gehört zu diesem Archiv. Nicht nur die sichtbaren Dateien
kopieren. Der erste Commit verwendet den GitHub-Namen IstiCusi und die zu diesem
Account gehörende GitHub-Noreply-Adresse. Für eigene spätere Commits kann die
lokale Git-Identität mit `git config user.name` und `git config user.email`
geprüft beziehungsweise angepasst werden.

Sollte inzwischen ein neuer Commit auf GitHub entstanden sein, zunächst
`git fetch origin` ausführen und den Stand ansehen. Die normale Push-Sperre
schützt dann die fremde Historie; ein erzwungener Push ist für diese Übergabe
nicht erforderlich.

## Konfiguration pflegen

Die eigenen Quelldateien, `lazy-lock.json`, Dokumentation, das Root-Bild und die
mitgelieferten historischen Berichte sind versioniert. Installierte Plugins,
Parser, Mason-Werkzeuge, Sitzungen und große Sicherungsarchive bleiben lokal.

```bash
git status
git diff
git add lua/keymaps.lua
git commit -m "Update navigation bindings"
git push
```

Die Dateinamen bei `git add` an die tatsächliche Änderung anpassen. Pluginstände
werden über Lazy verwaltet: `:Lazy restore` verwendet die Lockdatei;
`:Lazy update` verändert sie. Eine beabsichtigte Änderung der Pluginversionen
gehört zusammen mit den zugehörigen Konfigurationsanpassungen in einen Commit.

Neue Testberichte möglichst mit einem expliziten `--report /tmp/...`-Pfad
erstellen. `tests/results/` enthält die mit dem Upload übernommenen historischen
Nachweise; zusätzliche lokale Ergebnisse können unter `tests/results/local/`
liegen und werden ignoriert.

## Was aus dem Upload erhalten blieb

Der ausführbare Lua-Code, die Tastentabellen, `lazy-lock.json` und `vimphony.png`
wurden unverändert übernommen. Für das Repository wurden README, Installation,
Git-Regeln und die zugehörigen Erklärungsdateien aktualisiert. Der Dateiindex
und `config-manifest.json` berücksichtigen den neuen Dokumentationsstand.

Das inaktive ZIP `NICHT-AKTIV-Originale-und-Altstaende-2026-11-22.zip` ist bewusst
nicht enthalten. Es bleibt im ursprünglichen Upload erhalten. Historische
Vergleiche, die dieses ZIP benötigen, stehen unter
[Sicherung und Altstände](SICHERUNG-DE.md).
