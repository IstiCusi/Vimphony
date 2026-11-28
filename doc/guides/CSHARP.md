# C# mit deinem vorhandenen .NET-SDK 8

Dein Neovim sieht `/snap/dotnet-sdk/current`, SDK **8.0.407** und Runtime **8.0.14**.
Mason installiert die Sprachserver unter `installations/mason`; es installiert
oder aktualisiert das .NET-SDK selbst nicht.

Die persönliche Konfiguration legt deshalb zwei Paketversionen ausdrücklich fest:

| LSP-Name | Mason-Paket | Version | Grund |
| --- | --- | --- | --- |
| `csharp_ls` | `csharp-language-server` | `0.16.0` | Verwendet .NET 8; ab 0.17 wird ein neueres .NET benötigt. |
| `omnisharp` | `omnisharp` | `v1.39.15` | Die vorhandene Release-Datei passt zum Dateinamen der Mason-Registry. |

Beide Installationswünsche bleiben vorhanden. Wie bisher aktiviert
[`config/lsp.lua`](../../lua/config/lsp.lua) **csharp_ls** für C#-Puffer; OmniSharp
bleibt als installierter Server verfügbar. Es werden nicht zwei konkurrierende
C#-Server für denselben Puffer neu eingeschaltet. Tastenbelegungen bleiben gleich.

## Was die beiden Fehlermeldungen bedeuteten

Die am 22. November 2026 geprüfte Registry wählte `csharp-ls 0.24.0`.
Dieses Paket enthält einen Server für .NET 10. Das .NET-8-Installationsprogramm
meldet dabei irreführend eine fehlende `DotnetToolSettings.xml`. Die Meldung wurde
mit genau SDK 8.0.407 und dem echten NuGet-Paket reproduziert. Eine XML-Datei von
Hand anzulegen oder Neovim zu aktualisieren behebt diesen Versionskonflikt nicht.

Bei OmniSharp verwies dieselbe Registry auf
`v2.0.0/omnisharp-linux-x64-net6.0.zip`. Diese URL liefert HTTP 404. Die Version 2
bietet stattdessen `omnisharp-linux-x64.zip` an. Der vorübergehende Pin auf
1.39.15 benutzt die vorhandene `-net6.0.zip`-Datei. Deren mitgelieferte
`OmniSharp.runtimeconfig.json` erlaubt `rollForward: LatestMajor`; sie startet
auch mit deiner vorhandenen .NET-8-Runtime. Dafür wird keine globale
`DOTNET_ROLL_FORWARD`-Variable gesetzt.

Prisma wurde laut deinem Log beim zweiten Versuch erfolgreich installiert.

## Vollständige Konfiguration übernehmen

Die Übernahme des Ordners ist in [INSTALL.md](../../INSTALL.md) beschrieben.
Deine vorhandenen Installationen nicht löschen. Nach dem Austausch der
Konfigurationsdateien Neovim neu starten. Die fehlenden beiden Pakete werden
mit den festgelegten Versionen angefordert.

Eine gezielte Wiederholung ist in Neovim möglich:

```vim
:MasonInstall csharp-language-server@0.16.0 omnisharp@v1.39.15
```

Unter Neovim 0.11.4 können die normalen Startinformationen des C#-Servers eine
„Press ENTER“-Bestätigung auslösen. Enter bestätigt diese Information; danach
wird der Server weiter initialisiert. Das ist keine neue Installationsfehlermeldung.

Danach in `:Mason` die Installation kontrollieren und eine `.cs`-Datei in einem
Projekt mit `.csproj` oder `.sln` öffnen. `:checkhealth vim.lsp` zeigt den
verbundenen Server; `:checkhealth phonon` prüft nun auch, ob `dotnet` erreichbar ist.
Bei einem erneuten Fehler zeigt `:MasonLog` die eigentliche Meldung. Nichts wird
pauschal stumm geschaltet.

Ein bekannter interner Hinweis der mitgelieferten Mason-Revision lautet
`Failed to fetch versions for package Package(name=csharp-language-server)`.
Ihr NuGet-Compiler implementiert `get_versions` noch nicht. Bei einer ausdrücklichen
Versionswahl protokolliert Mason das und führt den echten NuGet-Download fort.
Dieser Hinweis ist kein Installationsabbruch; im geprüften Lauf folgen die
Erfolgsmeldung und ein funktionierender C#-Server. Die Konfiguration filtert ihn
nicht heraus. `mason_log_notes` im Testbericht hält ihn fest.

In einem Testlauf meldete Mason zusätzlich einen Timeout beim optionalen
OmniSharp-Konfigurationsschema. Die Installation und der Serverstart gelangen
trotzdem. Auch dieser Metadatenfehler bleibt im Prüfbericht sichtbar; ein
installierter Server und ein vollständig erfolgreicher Metadatenabruf sind
getrennte Aussagen.

## Bewusste Versionspflege

Die Einträge stehen in [`lua/plugins/mason.lua`](../../lua/plugins/mason.lua).
`lazy-lock.json` legt Plugin-Revisionen fest, **nicht** die heruntergeladenen
NuGet- oder Sprachserverversionen. `ensure_installed` installiert fehlende Pakete;
es stuft ein schon installiertes Paket nicht bei jedem Start herunter.
Manuelle Paketupdates in Mason können daher vom festgelegten Stand abweichen.

Der C#-Pin ist eine Kompatibilitätsentscheidung für dein vorhandenes SDK, keine
Aussage, dass 0.16 die neueste Serverversion ist. Nach einer späteren SDK-Umstellung
die Serverversion gemeinsam mit dem SDK testen und diesen Pin anpassen. Den
OmniSharp-Pin nach der Korrektur der Registry und einem Starttest neu beurteilen.
Eine Auswahl nach einer lediglich vermuteten SDK-Version gibt es nicht.

## Quellen und Prüfung

- [csharp-ls 0.16.0: Ziel .NET 8](https://www.nuget.org/packages/csharp-ls/0.16.0)
- [csharp-ls 0.17.0: Paket-Ziel .NET 9](https://www.nuget.org/packages/csharp-ls/0.17.0)
- [csharp-ls 0.24.0: Ziel und Voraussetzung .NET 10](https://www.nuget.org/packages/csharp-ls/0.24.0)
- [Maintainer-Erklärung zur irreführenden XML-Meldung](https://github.com/razzmatazz/csharp-language-server/issues/305)
- [OmniSharp 1.39.15](https://github.com/OmniSharp/omnisharp-roslyn/releases/tag/v1.39.15)
- [Mason-Registry für OmniSharp](https://github.com/mason-org/mason-registry/blob/main/packages/omnisharp/package.yaml)

Der separate [Installationstest](../../tests/csharp_install.py) lässt echte Downloads
zu und verwendet ein temporäres C#-Projekt. Die Grenzen und Ergebnisse stehen
im [Prüfbericht](VALIDATION.md). Dein Snap-Paket und Pop!_OS selbst werden dabei
nicht nachgebildet; getestet wird Linux x64 mit dem gleichen SDK und Runtime-Stand.
