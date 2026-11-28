#!/usr/bin/env bash
# Zeigt deklarierte GitHub-Quellen der Plugin-Konfiguration, ohne Neovim zu starten.
# Verschachtelte Abhängigkeiten werden erfasst; URLs und lokale Namen sind separat
# in doc/guides/PLUGIN-QUELLEN.md erklärt. Das Skript installiert oder ändert nichts.
set -eu
config_root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
rg --no-filename -o '"[a-zA-Z0-9_.-]+/[a-zA-Z0-9_.-]+"' "$config_root/lua/plugins" --glob '*.lua' | tr -d '"' | sort -u
