#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYSTEM_MODE=0
if [[ "${1:-}" == "--system" ]]; then
  SYSTEM_MODE=1
fi

BIN_SRC="$SCRIPT_DIR/vira"
if [[ ! -f "$BIN_SRC" && -f "$SCRIPT_DIR/ct" ]]; then
  BIN_SRC="$SCRIPT_DIR/ct"
fi

if [[ "$SYSTEM_MODE" -eq 1 ]]; then
  PREFIX="/usr/local"
  BIN_DIR="$PREFIX/bin"
  SHARE_DIR="$PREFIX/share/vira"
  mkdir -p "$BIN_DIR" "$SHARE_DIR"
  rm -f "$BIN_DIR/vira" "$BIN_DIR/ct" "$BIN_DIR/lang"
  install -m 755 "$BIN_SRC" "$BIN_DIR/vira"
  ln -sf "$BIN_DIR/vira" "$BIN_DIR/ct"
  ln -sf "$BIN_DIR/vira" "$BIN_DIR/lang"
else
  PREFIX="$HOME/.local"
  BIN_DIR="$PREFIX/bin"
  SHARE_DIR="$PREFIX/share/vira"
  mkdir -p "$BIN_DIR" "$SHARE_DIR"
  rm -f "$BIN_DIR/vira" "$BIN_DIR/ct" "$BIN_DIR/lang"
  install -m 755 "$BIN_SRC" "$SHARE_DIR/vira"
  cat > "$BIN_DIR/vira" << 'EOF'
#!/usr/bin/env bash
exec "$HOME/.local/share/vira/vira" "$@"
EOF
  chmod +x "$BIN_DIR/vira"
  ln -sf "$BIN_DIR/vira" "$BIN_DIR/ct"
  ln -sf "$BIN_DIR/vira" "$BIN_DIR/lang"
fi

for f in bi_runtime.ll dec_runtime.ll sd_runtime.ll net_runtime.ll README.md УЧЕБНИК.md; do
  if [[ -f "$SCRIPT_DIR/$f" ]]; then
    install -m 644 "$SCRIPT_DIR/$f" "$SHARE_DIR/$f"
  fi
done

if [[ -d "$HOME/.vscode/extensions" && -d "$SCRIPT_DIR/.vscode/lang-conc" ]]; then
  EXT_DST="$HOME/.vscode/extensions/vira-lang"
  rm -rf "$EXT_DST" "$HOME/.vscode/extensions/ct-lang-conc"
  cp -r "$SCRIPT_DIR/.vscode/lang-conc" "$EXT_DST"
  echo "VS Code расширение установлено в: $EXT_DST"
fi

if [[ "$SYSTEM_MODE" -eq 0 && ":$PATH:" != *":$BIN_DIR:"* ]]; then
  for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    if [[ -f "$rc" ]] && ! grep -q "$BIN_DIR" "$rc"; then
      echo "" >> "$rc"
      echo "export PATH=\"$BIN_DIR:\$PATH\"" >> "$rc"
      echo "Добавлен PATH в $rc"
    fi
  done
fi

echo "Vira успешно установлена!"
echo "  Бинарник: $BIN_DIR/vira (и симлинки ct, lang)"
echo "  Рантаймы: $SHARE_DIR"
"$BIN_DIR/vira" --version
