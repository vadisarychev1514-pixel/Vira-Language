#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYSTEM_MODE=0
if [[ "${1:-}" == "--system" ]]; then
  SYSTEM_MODE=1
fi

if [[ "$SYSTEM_MODE" -eq 1 ]]; then
  PREFIX="/usr/local"
  BIN_DIR="$PREFIX/bin"
  SHARE_DIR="$PREFIX/share/ct"
  mkdir -p "$BIN_DIR" "$SHARE_DIR"
  install -m 755 "$SCRIPT_DIR/ct" "$BIN_DIR/ct"
  ln -sf "$BIN_DIR/ct" "$BIN_DIR/lang"
else
  PREFIX="$HOME/.local"
  BIN_DIR="$PREFIX/bin"
  SHARE_DIR="$PREFIX/share/ct"
  mkdir -p "$BIN_DIR" "$SHARE_DIR"
  rm -f "$BIN_DIR/ct" "$BIN_DIR/lang"
  install -m 755 "$SCRIPT_DIR/ct" "$SHARE_DIR/ct"
  cat > "$BIN_DIR/ct" << 'EOF'
#!/usr/bin/env bash
exec "$HOME/.local/share/ct/ct" "$@"
EOF
  chmod +x "$BIN_DIR/ct"
  ln -sf "$BIN_DIR/ct" "$BIN_DIR/lang"
fi

for f in bi_runtime.ll dec_runtime.ll sd_runtime.ll README.md УЧЕБНИК.md; do
  if [[ -f "$SCRIPT_DIR/$f" ]]; then
    install -m 644 "$SCRIPT_DIR/$f" "$SHARE_DIR/$f"
  fi
done

# Установка расширения VS Code (подсказки слов, hover, подсветка)
if [[ -d "$HOME/.vscode/extensions" && -d "$SCRIPT_DIR/.vscode/lang-conc" ]]; then
  EXT_DST="$HOME/.vscode/extensions/ct-lang-conc"
  rm -rf "$EXT_DST"
  cp -r "$SCRIPT_DIR/.vscode/lang-conc" "$EXT_DST"
  echo "VS Code расширение установлено в: $EXT_DST"
fi

# Добавление ~/.local/bin в PATH при пользовательской установке
if [[ "$SYSTEM_MODE" -eq 0 && ":$PATH:" != *":$BIN_DIR:"* ]]; then
  for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    if [[ -f "$rc" ]] && ! grep -q "$BIN_DIR" "$rc"; then
      echo "" >> "$rc"
      echo "export PATH=\"$BIN_DIR:\$PATH\"" >> "$rc"
      echo "Добавлен PATH в $rc"
    fi
  done
fi

echo "CT успешно установлен!"
echo "  Бинарник: $BIN_DIR/ct (и симлинк lang)"
echo "  Рантаймы: $SHARE_DIR"
"$BIN_DIR/ct" --version
