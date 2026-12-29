# dotfiles

Configuração pessoal para GitHub Codespaces.

## O que faz
`install.sh` roda na criação de cada codespace e:
1. Cria `~/.wakatime.cfg` a partir do secret `WAKATIME_API_KEY` do Codespaces.
2. Instala o Claude Code com o instalador nativo oficial, se ainda não estiver instalado, e põe `~/.local/bin` no PATH (`~/.bashrc` e, se existir, `~/.zshrc`).
3. Instala o plugin oficial do WakaTime no Claude Code, para trackear tempo de sessão e linhas geradas.
4. Prepara a extensão do WakaTime no VS Code, para trackear também o que eu digito no editor. Ela é instalada na criação do codespace, pelo servidor do VS Code que já vem no disco. Como reserva, o primeiro terminal do VS Code confere em segundo plano se ela está lá e instala se faltar. Se ela não aparecer, veja `~/.wakatime-vscode.log`.
5. Liga `~/.claude/CLAUDE.md` a `claude/CLAUDE.md` deste repositório: minhas regras de trabalho com o Claude Code, que valem em todo projeto.

Para usar fora do Codespaces, clone o repositório e rode `./install.sh`.

## Setup (uma vez)
1. GitHub > Settings > Codespaces > Secrets: criar `WAKATIME_API_KEY` com a chave de https://wakatime.com/settings/api-key
2. GitHub > Settings > Codespaces > Dotfiles: selecionar este repositório e ativar "Automatically install dotfiles".
3. Login do Claude Code sem precisar logar em cada codespace: rodar `claude setup-token` uma vez (o token vale um ano) e salvar o token em GitHub > Settings > Codespaces > Secrets como `CLAUDE_CODE_OAUTH_TOKEN`. Se ele for salvo com quebra de linha, o `install.sh` configura os terminais para removê-la.

## A cada projeto novo
Os secrets do Codespaces só chegam aos repositórios liberados. Em GitHub > Settings > Codespaces > Secrets, edite `WAKATIME_API_KEY` e `CLAUDE_CODE_OAUTH_TOKEN` e marque o repositório novo em "Repository access", antes de criar o codespace.

Mudanças neste repositório só valem para codespaces criados depois delas.

## Testes
`tests/install_test.sh` testa a lógica do `install.sh` sem rede. O GitHub Actions roda esse teste e também a instalação real em um contêiner limpo.
