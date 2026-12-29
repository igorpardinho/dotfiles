#!/usr/bin/env bash
# Dotfiles do Igor para GitHub Codespaces
# Instala o Claude Code, o plugin WakaTime nele (chave vinda do secret
# WAKATIME_API_KEY do Codespaces), prepara a extensão WakaTime do VS Code e
# liga o CLAUDE.md global.
set -u

# 1) ~/.wakatime.cfg a partir do secret (nunca commitar a chave)
if [ -n "${WAKATIME_API_KEY:-}" ]; then
  cat > "$HOME/.wakatime.cfg" <<CFG
[settings]
api_key = $WAKATIME_API_KEY
CFG
  chmod 600 "$HOME/.wakatime.cfg"
  echo "[dotfiles] ~/.wakatime.cfg criado a partir do secret"
else
  echo "[dotfiles] AVISO: secret WAKATIME_API_KEY nao encontrado; WakaTime nao vai enviar dados"
fi

# 2) Claude Code (instalador nativo oficial) e ~/.local/bin no PATH
export PATH="$HOME/.local/bin:$PATH"
for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
  [ -f "$rc" ] || [ "$rc" = "$HOME/.bashrc" ] || continue
  if ! grep -qF '# dotfiles: ~/.local/bin no PATH' "$rc" 2>/dev/null; then
    printf '\n# dotfiles: ~/.local/bin no PATH\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$rc"
    echo "[dotfiles] ~/.local/bin adicionado ao PATH em $rc"
  fi
  # Um token copiado de um terminal estreito pode vir com quebra de linha
  if ! grep -qF '# dotfiles: limpa o token do Claude' "$rc" 2>/dev/null; then
    cat >> "$rc" <<'RC'

# dotfiles: limpa o token do Claude (espaços e quebras de linha)
if [ -n "${CLAUDE_CODE_OAUTH_TOKEN:-}" ]; then
  export CLAUDE_CODE_OAUTH_TOKEN="${CLAUDE_CODE_OAUTH_TOKEN//[[:space:]]/}"
fi
RC
  fi
  # Reserva do passo 4: o primeiro terminal do VS Code garante a extensão, em
  # segundo plano (o comando code só funciona ali, e não durante este script)
  if ! grep -qF '# dotfiles: extensão WakaTime' "$rc" 2>/dev/null; then
    cat >> "$rc" <<'RC'

# dotfiles: extensão WakaTime no VS Code (instala uma vez)
if [ -n "${VSCODE_IPC_HOOK_CLI:-}" ] && [ ! -e "$HOME/.wakatime-vscode-instalada" ]; then
  ( { code --install-extension WakaTime.vscode-wakatime &&
      touch "$HOME/.wakatime-vscode-instalada"; } > "$HOME/.wakatime-vscode.log" 2>&1 & )
fi
RC
    echo "[dotfiles] extensao WakaTime sera conferida no primeiro terminal do VS Code ($rc)"
  fi
done
if command -v claude >/dev/null 2>&1; then
  echo "[dotfiles] claude ja instalado: $(command -v claude)"
else
  curl -fsSL https://claude.ai/install.sh | bash || true
  if command -v claude >/dev/null 2>&1; then
    echo "[dotfiles] Claude Code instalado: $(command -v claude)"
  else
    echo "[dotfiles] AVISO: falha ao instalar o Claude Code"
  fi
fi

if [ -n "${CLAUDE_CODE_OAUTH_TOKEN:-}" ]; then
  export CLAUDE_CODE_OAUTH_TOKEN="${CLAUDE_CODE_OAUTH_TOKEN//[[:space:]]/}"
else
  echo "[dotfiles] AVISO: secret CLAUDE_CODE_OAUTH_TOKEN nao encontrado; o Claude Code vai pedir login"
fi

# 3) Plugin WakaTime no Claude Code (se o claude estiver instalado)
if command -v claude >/dev/null 2>&1; then
  claude plugin marketplace add https://github.com/wakatime/claude-code-wakatime.git || true
  if claude plugin i claude-code-wakatime@wakatime; then
    echo "[dotfiles] plugin claude-code-wakatime instalado"
  else
    echo "[dotfiles] AVISO: falha ao instalar o plugin claude-code-wakatime"
  fi
else
  echo "[dotfiles] claude nao encontrado neste codespace; plugin nao instalado"
fi

# 4) Extensão WakaTime no VS Code, pelo servidor que já vem no disco do
# codespace. Essa pasta não é documentada; se ela mudar, vale a reserva acima
VSCODE_SERVIDORES="${VSCODE_SERVIDORES:-/vscode/bin/linux-x64}"
servidor="$(
  for dir in "$VSCODE_SERVIDORES"/*/; do
    [ -x "${dir}bin/code-server" ] || continue
    data="$(grep -oE '"date": *"[^"]+"' "${dir}product.json" 2>/dev/null | cut -d'"' -f4)"
    printf '%s %s\n' "${data:-0}" "${dir}bin/code-server"
  done | sort | tail -n 1 | cut -d' ' -f2-
)"
if [ -z "$servidor" ]; then
  echo "[dotfiles] servidor do VS Code nao encontrado; a extensao WakaTime fica para o primeiro terminal"
elif timeout 60 "$servidor" --server-data-dir "$HOME/.vscode-remote" \
  --extensions-dir "$HOME/.vscode-remote/extensions" \
  --install-extension WakaTime.vscode-wakatime </dev/null; then
  echo "[dotfiles] extensao WakaTime instalada no VS Code"
else
  echo "[dotfiles] AVISO: falha ao instalar a extensao WakaTime; o primeiro terminal do VS Code tenta de novo"
fi

# 5) CLAUDE.md global: regras de trabalho que valem em todo projeto
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$HOME/.claude"
if [ -e "$HOME/.claude/CLAUDE.md" ] && [ ! -L "$HOME/.claude/CLAUDE.md" ]; then
  mv "$HOME/.claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md.bak"
  echo "[dotfiles] ~/.claude/CLAUDE.md antigo salvo em ~/.claude/CLAUDE.md.bak"
fi
ln -sf "$DOTFILES_DIR/claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
echo "[dotfiles] ~/.claude/CLAUDE.md ligado a $DOTFILES_DIR/claude/CLAUDE.md"
