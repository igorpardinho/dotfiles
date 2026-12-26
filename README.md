# dotfiles

Configuração pessoal para GitHub Codespaces.

## O que faz
`install.sh` roda na criação de cada codespace e:
1. Cria `~/.wakatime.cfg` a partir do secret `WAKATIME_API_KEY` do Codespaces.
2. Instala o plugin oficial do WakaTime no Claude Code, para trackear tempo de sessão e linhas geradas.
3. Liga `~/.claude/CLAUDE.md` a `claude/CLAUDE.md` deste repositório: minhas regras de trabalho com o Claude Code, que valem em todo projeto.

Para usar fora do Codespaces, clone o repositório e rode `./install.sh`.

## Setup (uma vez)
1. GitHub > Settings > Codespaces > Secrets: criar `WAKATIME_API_KEY` com a chave de https://wakatime.com/settings/api-key
2. GitHub > Settings > Codespaces > Dotfiles: selecionar este repositório e ativar "Automatically install dotfiles".
