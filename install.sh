#!/usr/bin/env bash
# Dotfiles do Igor para GitHub Codespaces
# Instala o plugin WakaTime no Claude Code e configura a chave a partir
# do secret WAKATIME_API_KEY do Codespaces (Settings > Codespaces > Secrets).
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

# 2) Plugin WakaTime no Claude Code (se o claude estiver instalado)
if command -v claude >/dev/null 2>&1; then
  claude plugin marketplace add https://github.com/wakatime/claude-code-wakatime.git || true
  claude plugin i claude-code-wakatime@wakatime || true
  echo "[dotfiles] plugin claude-code-wakatime instalado"
else
  echo "[dotfiles] claude nao encontrado neste codespace; plugin nao instalado"
fi

# 3) CLAUDE.md global: regras de trabalho que valem em todo projeto
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$HOME/.claude"
if [ -e "$HOME/.claude/CLAUDE.md" ] && [ ! -L "$HOME/.claude/CLAUDE.md" ]; then
  mv "$HOME/.claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md.bak"
  echo "[dotfiles] ~/.claude/CLAUDE.md antigo salvo em ~/.claude/CLAUDE.md.bak"
fi
ln -sf "$DOTFILES_DIR/claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
echo "[dotfiles] ~/.claude/CLAUDE.md ligado a $DOTFILES_DIR/claude/CLAUDE.md"
