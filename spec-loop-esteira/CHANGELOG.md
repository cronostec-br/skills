# Changelog da skill spec-loop-esteira

## 2026-10-04

- Primeira versão.

## 2026-10-04 (2)

- A esteira passa a ser uma abstração do `/goal` do Claude Code. Cada fatia vira um goal cujo critério de parada é o aceite dela (verificação aprovada, critérios da seção 10, aprendizado aplicado, commit). Motivo: usar o avaliador independente do Claude Code como critério de parada, em vez de depender do julgamento de quem implementou.
- Cada fatia tem duas invocações: fase A (escolhe, refina a spec com o aprendizado das anteriores e escreve o goal) e fase B (o goal). O laço externo só termina com `situacao: concluida`.
- Novo `references/goal.md` com o modelo da condição. O avaliador só lê a conversa, então a fase B termina com um bloco de fechamento que mostra a evidência.
- Goal que termina duas vezes sem aceite nem bloqueio leva a fatia a bloqueio registrado, e o laço segue.
- Modo de permissão padrão `auto`, log em stream-json.

## 2026-10-04 (3)

- Aceite determinístico: `aceite.sh` confere exemplos testados, testes, lint, typecheck, testes de outras fatias intactos, commit, aprendizado e verificação. A condição do goal exige "ACEITE OK". Motivo: o avaliador do /goal só lê a conversa e confere a evidência que o próprio agente escolheu mostrar.
- Paralelismo de fatias independentes em ondas, com worktrees, slots e integração ordenada (fase C). Motivo: ganho de tempo de relógio sem perder a propagação de aprendizado entre ondas.
- Aprendizado registrado na fase B em arquivo por fatia e aplicado na fase C, para fatias paralelas não disputarem o domínio. ADRs numeradas só na integração.
- Peso proporcional ao tamanho: fatia P sem squad e sem consultores; multilente só em G ou crítica. Motivo: custo e tempo sem retorno em fatia pequena.
- Orçamento: limites de tempo, turnos e custo por tamanho e orçamento total, vindos da política; custo registrado por fatia e estimado até o fim.
- Retrospectiva no encerramento, com números de reprovações, falhas de aceite, advisor, bloqueios e paralelismo, para alimentar a evolução das skills.
