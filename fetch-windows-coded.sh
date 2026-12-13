#!/usr/bin/env bash
# Baixa o OpenCode para Windows, aplica o rebrand CODE e salva como coded.exe.
# Uso:
#   bash ~/coded-windows/fetch-windows-coded.sh                    # windows-x64, 2.4.2
#   bash ~/coded-windows/fetch-windows-coded.sh windows-arm64 2.4.2
#   bash ~/coded-windows/fetch-windows-coded.sh windows-x64-baseline 2.4.2
set -euo pipefail

TARGET="${1:-windows-x64}"
VERSION="${2:-2.4.2}"
BASE="$HOME/coded-windows"
REBRAND="$HOME/.local/share/coded/rebrand.py"

case "$TARGET" in
  windows-x64|windows-x64-baseline|windows-arm64) ;;
  *) echo "Alvo invalido: $TARGET" >&2; exit 1 ;;
esac
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Versao invalida" >&2; exit 1; }
[ -f "$REBRAND" ] || { echo "rebrand.py nao encontrado: $REBRAND" >&2; exit 1; }

TMP="$(mktemp -d /tmp/opencode/win-coded.XXXXXX)"
trap 'rm -rf "$TMP"' EXIT
PKG="@opencode/cli-$TARGET"
URL="https://registry.npmjs.org/$PKG/-/cli-$TARGET-$VERSION.tgz"

echo "==> Baixando $PKG@$VERSION"
curl -fsSL -o "$TMP/cli.tgz" "$URL"
echo "==> Extraindo"
tar -xzf "$TMP/cli.tgz" -C "$TMP"
EXE="$TMP/package/bin/opencode.exe"
[ -f "$EXE" ] || { echo "opencode.exe ausente no pacote npm" >&2; exit 1; }

echo "==> Aplicando rebrand CODE"
python3 "$REBRAND" "$EXE"
echo "==> Verificando"
python3 "$REBRAND" --check "$EXE" || true

mkdir -p "$BASE"
mv "$EXE" "$BASE/coded.exe"
chmod 755 "$BASE/coded.exe"
echo ""
echo "Pronto: $BASE/coded.exe"
echo "  alvo    : $TARGET"
echo "  versao  : $VERSION"
echo "  tamanho : $(du -h "$BASE/coded.exe" | cut -f1)"
echo "  sha256  : $(sha256sum "$BASE/coded.exe" | cut -d' ' -f1)"
echo ""
echo "Agora rode: bash $BASE/build.sh"
