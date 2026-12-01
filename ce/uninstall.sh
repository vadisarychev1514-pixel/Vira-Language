#!/usr/bin/env bash
set -euo pipefail

if [[ "${1:-}" == "--system" ]]; then
  rm -f /usr/local/bin/ct /usr/local/bin/lang
  rm -rf /usr/local/share/ct
  echo "CT удалён из /usr/local."
else
  rm -f "$HOME/.local/bin/ct" "$HOME/.local/bin/lang"
  rm -rf "$HOME/.local/share/ct"
  rm -rf "$HOME/.vscode/extensions/ct-lang-conc"
  echo "CT удалён из ~/.local и ~/.vscode/extensions."
fi
