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

# Token salvo com quebra de linha (cópia de um terminal estreito)
le_token() { # le_token shell arquivo-rc token
  env -i HOME="$TMP/home" PATH=/usr/bin:/bin CLAUDE_CODE_OAUTH_TOKEN="$3" \
    "$1" -c '. "$1"; printf %s "${CLAUDE_CODE_OAUTH_TOKEN-ausente}"' _ "$TMP/home/$2"
}
touch "$TMP/home/.zshrc"
printf '#!/bin/bash\nprintf %%s "$CLAUDE_CODE_OAUTH_TOKEN" > "$HOME/token-visto"\n' > "$TMP/bin/claude"
roda CLAUDE_CODE_OAUTH_TOKEN=$'abc\n def\r\n' >/dev/null
checa "limpa o token durante a instalação" test "$(cat "$TMP/home/token-visto")" = abcdef
checa "limpa o token no bash" test "$(le_token bash .bashrc $'abc\n def\r\n')" = abcdef
if command -v zsh >/dev/null; then
  checa "limpa o token no zsh" test "$(le_token zsh .zshrc $'abc\n def\r\n')" = abcdef
else
  echo "pulo - limpa o token no zsh (zsh não instalado)"
fi
checa "não cria token quando ele falta" test "$(env -i HOME="$TMP/home" PATH=/usr/bin:/bin bash -c '. "$HOME/.bashrc"; echo "${CLAUDE_CODE_OAUTH_TOKEN-ausente}"')" = ausente
checa "não duplica a limpeza do token" test "$(grep -c '^# dotfiles: limpa' "$TMP/home/.bashrc")" = 1
checa "não grava o token no .bashrc" nao_contem "$(cat "$TMP/home/.bashrc")" abc

# Extensão WakaTime na criação do codespace, pelo servidor do VS Code em disco
servidor_falso() { # servidor_falso versão data
  mkdir -p "$TMP/vscode/$1/bin"
  printf '{\n  "date": "%s"\n}\n' "$2" > "$TMP/vscode/$1/product.json"
  printf '#!/bin/bash\necho "%s $*" >> "$HOME/servidor-chamado"\nexit "${SERVIDOR_RC:-0}"\n' "$1" > "$TMP/vscode/$1/bin/code-server"
  chmod +x "$TMP/vscode/$1/bin/code-server"
}
saida="$(roda VSCODE_SERVIDORES="$TMP/vscode")"
checa "sem servidor do VS Code, deixa para o terminal" contem "$saida" "servidor do VS Code nao encontrado"
servidor_falso aaa 2026-12-19T00:41:15Z
servidor_falso bbb 2026-11-07T00:56:09Z
saida="$(roda VSCODE_SERVIDORES="$TMP/vscode")"
checa "instala a extensão com o servidor mais novo" grep -qx -- "aaa --server-data-dir $TMP/home/.vscode-remote --extensions-dir $TMP/home/.vscode-remote/extensions --install-extension WakaTime.vscode-wakatime" "$TMP/home/servidor-chamado"
checa "chama o servidor uma vez só" test "$(wc -l < "$TMP/home/servidor-chamado" 2>/dev/null)" -eq 1
checa "avisa extensão instalada" contem "$saida" "extensao WakaTime instalada no VS Code"
saida="$(roda VSCODE_SERVIDORES="$TMP/vscode" SERVIDOR_RC=1)"
checa "não diz que instalou a extensão quando falha" nao_contem "$saida" "extensao WakaTime instalada no VS Code"
checa "avisa que a extensão falhou" contem "$saida" "AVISO: falha ao instalar a extensao WakaTime"
checa "continua a instalação depois da falha" contem "$saida" "CLAUDE.md ligado"

# Extensão WakaTime: instalada pelo primeiro terminal aberto dentro do VS Code
MARCA="$TMP/home/.wakatime-vscode-instalada"
printf '#!/bin/bash\necho "$*" >> "$HOME/code-chamado"\nexit "${CODE_RC:-0}"\n' > "$TMP/bin/code"
chmod +x "$TMP/bin/code"
abre_terminal() { # abre_terminal shell arquivo-rc [VAR=valor...]
  local sh="$1" rc="$2"; shift 2
  env -i HOME="$TMP/home" PATH="$TMP/bin:/usr/bin:/bin" "$@" "$sh" -c '. "$1"' _ "$TMP/home/$rc"
}
espera() { # espera até 5s o comando dar certo (a instalação roda em segundo plano)
  local _; for _ in $(seq 50); do "$@" 2>/dev/null && return 0; sleep 0.1; done; return 1
}
chamadas() { [ "$(wc -l < "$TMP/home/code-chamado")" -eq "$1" ]; }

abre_terminal bash .bashrc; sleep 0.5
checa "não chama o code fora do VS Code" test ! -e "$TMP/home/code-chamado"
abre_terminal bash .bashrc VSCODE_IPC_HOOK_CLI=/tmp/falso CODE_RC=1
checa "chama o code no terminal do VS Code" espera grep -qx -- '--install-extension WakaTime.vscode-wakatime' "$TMP/home/code-chamado"
sleep 0.5
checa "não marca como instalada quando falha" test ! -e "$MARCA"
abre_terminal bash .bashrc VSCODE_IPC_HOOK_CLI=/tmp/falso
checa "tenta de novo depois de uma falha" espera chamadas 2
checa "marca como instalada quando dá certo" espera test -e "$MARCA"
abre_terminal bash .bashrc VSCODE_IPC_HOOK_CLI=/tmp/falso; sleep 0.5
checa "não reinstala nos terminais seguintes" chamadas 2
if command -v zsh >/dev/null; then
  rm -f "$MARCA"
  abre_terminal zsh .zshrc VSCODE_IPC_HOOK_CLI=/tmp/falso
  checa "instala também pelo zsh" espera chamadas 3
else
  echo "pulo - instala também pelo zsh (zsh não instalado)"
fi
checa "não duplica o bloco da extensão" test "$(grep -c '^# dotfiles: extensão WakaTime' "$TMP/home/.bashrc")" = 1

echo "$falhas falha(s)"
[ "$falhas" -eq 0 ]
