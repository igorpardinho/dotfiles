#!/usr/bin/env bash
# Testa a lógica do install.sh sem rede: HOME temporário, claude e curl falsos.
set -u
RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
falhas=0

checa() { # checa "descrição" comando...
  local nome="$1"; shift
  if "$@"; then echo "ok   - $nome"; else echo "ERRO - $nome"; falhas=$((falhas + 1)); fi
}
contem() { grep -qF -- "$2" <<<"$1"; }
nao_contem() { ! contem "$1" "$2"; }
roda() { env -i HOME="$TMP/home" PATH="$TMP/bin:/usr/bin:/bin" "$@" "$RAIZ/install.sh" 2>&1; }

mkdir -p "$TMP/bin" "$TMP/home/.claude"
echo antigo > "$TMP/home/.claude/CLAUDE.md"
printf '#!/bin/bash\nexit "${CLAUDE_RC:-0}"\n' > "$TMP/bin/claude"
printf '#!/bin/bash\nexit 1\n' > "$TMP/bin/curl"
chmod +x "$TMP/bin/claude" "$TMP/bin/curl"

checa "install.sh é executável" test -x "$RAIZ/install.sh"

saida="$(roda WAKATIME_API_KEY=chave-falsa CLAUDE_CODE_OAUTH_TOKEN=token-falso)"
checa "grava a chave do WakaTime" grep -qx 'api_key = chave-falsa' "$TMP/home/.wakatime.cfg"
checa "protege o .wakatime.cfg" test "$(stat -c %a "$TMP/home/.wakatime.cfg" 2>/dev/null)" = 600
checa "liga o CLAUDE.md global" test "$TMP/home/.claude/CLAUDE.md" -ef "$RAIZ/claude/CLAUDE.md"
checa "guarda o CLAUDE.md antigo" grep -qx antigo "$TMP/home/.claude/CLAUDE.md.bak"
checa "avisa plugin instalado" contem "$saida" "plugin claude-code-wakatime instalado"
checa "não avisa sobre secrets presentes" nao_contem "$saida" "AVISO: secret"

saida="$(roda CLAUDE_RC=1)"
checa "não diz que instalou o plugin quando falha" nao_contem "$saida" "plugin claude-code-wakatime instalado"
checa "avisa que o plugin falhou" contem "$saida" "AVISO: falha ao instalar o plugin"
checa "avisa que falta WAKATIME_API_KEY" contem "$saida" "AVISO: secret WAKATIME_API_KEY"
checa "avisa que falta CLAUDE_CODE_OAUTH_TOKEN" contem "$saida" "AVISO: secret CLAUDE_CODE_OAUTH_TOKEN"
checa "não duplica o PATH" test "$(grep -c '^export PATH' "$TMP/home/.bashrc" 2>/dev/null)" = 1

echo "$falhas falha(s)"
[ "$falhas" -eq 0 ]
