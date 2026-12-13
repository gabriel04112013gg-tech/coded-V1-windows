#!/usr/bin/env bash
# Gera o pacote 'coded-windows-package.zip' com o CODE completo para Windows.
# Uso: bash ~/coded-windows/build.sh
# Segredos (token, auth, .env, banco de pagamentos) sao excluidos de proposito.
set -euo pipefail

BASE="$HOME/coded-windows"
HOME_DIR="$HOME"
CONF="$HOME_DIR/.config/opencode"
BIN="$HOME_DIR/.local/bin"
SHARE="$HOME_DIR/.local/share/coded"
STAGE="$(mktemp -d /tmp/opencode/coded-windows-stage.XXXXXX)"
trap 'rm -rf "$STAGE"' EXIT

PKG="$BASE/coded-windows-package.zip"

echo "==> Preparando pacote em $STAGE"
mkdir -p "$BASE" "$STAGE/config" "$STAGE/local-bin" "$STAGE/share-coded"

# 1) Configuracao do CODE (sem segredos e sem transcricoes de memoria)
rsync -a \
  --exclude '.coded-auth' \
  --exclude '.coded-token' \
  --exclude '.coded-dev-license.json' \
  --exclude 'coded-pay.env' \
  --exclude 'coded-pay-user.json' \
  --exclude 'payments.db' \
  --exclude 'memory/sessions/' \
  --exclude '*.env' \
  --exclude '.env' \
  --exclude '*.pem' \
  --exclude '*.key' \
  --exclude '*token*' \
  --exclude '*secret*' \
  --exclude '*credential*' \
  --exclude '*.bak-*' \
  --exclude '*.pristine-*' \
  --exclude '__pycache__/' \
  --exclude '*.pyc' \
  --exclude '.git/' \
  --exclude '*.log' \
  "$CONF/" "$STAGE/config/"

# 2) Scripts coded-* do Linux (referencia; no Windows o comando e coded.cmd)
find "$BIN" -maxdepth 1 -type f -name 'coded*' -exec cp -p {} "$STAGE/local-bin/" \;

# 3) VERSION, rebrand.py e testes
cp -p "$SHARE/VERSION" "$STAGE/share-coded/" 2>/dev/null || printf '0.1.2\n' > "$STAGE/share-coded/VERSION"
[ -f "$SHARE/rebrand.py" ] && cp -p "$SHARE/rebrand.py" "$STAGE/share-coded/"
[ -d "$SHARE/tests" ] && cp -a "$SHARE/tests" "$STAGE/share-coded/tests"

# 4) Binario CODE ja rebrandado, instalador e instrucoes
if [ ! -f "$BASE/coded.exe" ]; then
  echo "ERRO: $BASE/coded.exe nao encontrado. Rode antes: bash $BASE/fetch-windows-coded.sh" >&2
  exit 1
fi
cp -p "$BASE/coded.exe" "$STAGE/coded.exe"
cp -p "$BASE/install-coded.ps1" "$STAGE/"
cp -p "$BASE/LEIA-ME.md" "$STAGE/"

# 5) Verificacao de seguranca: nada que pareca segredo pode entrar no pacote
if grep -rIlE 'MP_ACCESS_TOKEN[[:space:]]*=|MP_WEBHOOK_SECRET[[:space:]]*=|BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY|ghp_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{24,}' "$STAGE/config" 2>/dev/null | grep -q .; then
  echo "ERRO: possivel segredo detectado no pacote. Abortando." >&2
  grep -rIlE 'MP_ACCESS_TOKEN[[:space:]]*=|MP_WEBHOOK_SECRET[[:space:]]*=|BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY|ghp_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{24,}' "$STAGE/config" >&2
  exit 1
fi
for forbidden in '.coded-token' '.coded-auth' 'coded-pay.env' 'payments.db' 'coded-pay-user.json'; do
  if [ -e "$STAGE/config/$forbidden" ]; then
    echo "ERRO: arquivo sensivel vazou para o pacote: $forbidden" >&2
    exit 1
  fi
done

# 6) Remove caches Python (podem conter caminhos antigos) e portabiliza os caminhos
find "$STAGE" -depth -type d -name '__pycache__' -exec rm -rf {} +
find "$STAGE" -type f -name '*.pyc' -delete

#    (grep -I ignora binarios; apenas arquivos de texto sao alterados)
grep -rIl '/home/gabriel-137' "$STAGE" 2>/dev/null | while IFS= read -r f; do
  sed -i 's#/home/gabriel-137#{{CODE_HOME}}#g' "$f"
done
if grep -rIl '/home/gabriel-137' "$STAGE" 2>/dev/null | grep -q .; then
  echo "ERRO: ainda existem caminhos Linux no pacote." >&2
  exit 1
fi

# 7) Manifesto e ZIP (recria o arquivo: zip -r so atualiza entradas antigas)
rm -f "$PKG" "$PKG.sha256"
( cd "$STAGE" && find . -type f -print0 | sort -z | xargs -0 sha256sum > MANIFEST.sha256 )
( cd "$STAGE" && zip -q -r "$PKG" . )
sha256sum "$PKG" > "$PKG.sha256"

FILES="$(find "$STAGE" -type f ! -name MANIFEST.sha256 | wc -l)"
echo ""
echo "Pacote pronto: $PKG"
echo "  arquivos   : $FILES"
echo "  tamanho    : $(du -h "$PKG" | cut -f1)"
echo "  sha256     : $(cut -d' ' -f1 "$PKG.sha256")"
echo "  excluidos  : .coded-token, .coded-auth, coded-pay.env, coded-pay-user.json, payments.db, memory/sessions/, *.pem, *.key, *.env"
echo ""
echo "Proximo passo: copie $PKG para o Windows, extraia o ZIP e rode:"
echo "  powershell -NoProfile -ExecutionPolicy Bypass -File .\\install-coded.ps1"
