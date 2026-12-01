#!/usr/bin/env bash
set -euo pipefail

if [[ "${1:-}" == "--system" ]]; then
  rm -f /usr/local/bin/vira /usr/local/bin/ct /usr/local/bin/lang
  rm -rf /usr/local/share/vira /usr/local/share/ct
  echo "Vira удалена из /usr/local."
else
  rm -f "$HOME/.local/bin/vira" "$HOME/.local/bin/ct" "$HOME/.local/bin/lang"
  rm -rf "$HOME/.local/share/vira" "$HOME/.local/share/ct"
  rm -rf "$HOME/.vscode/extensions/vira-lang" "$HOME/.vscode/extensions/ct-lang-conc"
  echo "Vira удалена из ~/.local и ~/.vscode/extensions."
fi
