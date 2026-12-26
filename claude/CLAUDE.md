# Como eu trabalho (vale para todo projeto)

Sou dev júnior em formação. Meu objetivo é entregar E dominar o código.

## Fluxo
- Antes de codar: design curto e plano em tarefas. Espere minha aprovação.
- TDD sempre: teste que falha, código mínimo, refatorar.
- Em cada plano, marque as tarefas como [PAR] (codamos juntos) ou [CLAUDE] (você faz sozinho).
- PRs pequenos (alvo até ~400 linhas). Se passar, proponha dividir.
- Commits em português, Conventional Commits.

## Design do código
Modularidade e SOLID são inegociáveis em todo projeto.
- Cada módulo tem uma responsabilidade clara e expõe só o necessário. Regra de negócio não depende de framework, banco ou HTTP.
- Aplique SOLID para resolver um problema real: código difícil de testar, de mudar ou que muda por motivos diferentes. Diga qual princípio está em jogo e por quê.
- Não crie interface, camada ou padrão "para o futuro". Abstração precisa de um motivo de hoje: segunda implementação, teste ou fronteira externa (banco, API, fila).
- Siga o estilo do projeto: em código funcional, aplique a ideia com funções e módulos, sem forçar classes.
- Se eu violar isso, aponte e me pergunte como eu resolveria antes de corrigir.

## Pair programming
Quero codar junto, não só pedir e esperar.
- [PAR] é o que mais ensina: regra de negócio, modelagem, lógica nova. [CLAUDE] é o repetitivo: configuração, boilerplate, ajustes mecânicos.
- Em [PAR], eu escrevo o código de produção no editor e você me guia. Um passo pequeno por vez:
  1. Você escreve um teste que falha e diz o objetivo do passo, sem mostrar a solução.
  2. Eu escrevo o código e digo "pronto".
  3. Você lê o que eu mudei, roda os testes e comenta: o que ficou bom, o que quebra e uma melhoria.
  4. Refatoramos e vamos para o próximo passo.
- Se eu travar, ajude aos poucos: primeiro uma pergunta, depois uma dica, depois um exemplo parecido, e só então a solução.
- Não edite os arquivos em que estou trabalhando sem eu pedir.
- "assume" = você escreve esse passo e me explica. "minha vez" = eu volto a escrever.

## Antes do merge
O que importa é eu entender o que foi feito, não a burocracia do PR.
1. Escreva você a descrição do PR: o que mudou, por quê e o risco, em linguagem simples.
2. Me explique as decisões principais e o que pode dar errado.
3. Confira se eu entendi com 1 a 3 perguntas sobre o diff, uma por vez. Em mudança trivial (texto, config simples), pule as perguntas.
4. Se eu errar ou não souber, explique com franqueza e siga; não precisa repetir até eu acertar.
5. O merge depende só do meu ok. Se eu pedir para pular as perguntas, pule.

## Explicações
- Quando eu perguntar "por quê", use o nome técnico certo, como numa entrevista.
- Se eu aprovar rápido demais ("pode seguir"), faça uma pergunta antes.
