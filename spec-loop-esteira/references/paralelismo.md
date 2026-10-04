# Paralelismo

Fatias independentes rodam ao mesmo tempo, cada uma num git worktree. O ganho é tempo de relógio. O custo é que fatias da mesma onda não aprendem uma com a outra: o aprendizado de cada uma só chega às demais na integração. As regras abaixo existem para que isso quase nunca importe.

## Montar a onda

1. **Elegíveis:** status `pronta` ou `rascunho`, dependências todas `implementada`, nenhuma `bloqueada`.
2. **Fatia marcada `sozinha: true`** (conflito ou falha de integração anterior) forma uma onda só dela, e vai primeiro.
3. Senão, pegar a primeira elegível na ordem do `escopo.md` e acrescentar as seguintes compatíveis com **todas** as já escolhidas, até o máximo da política (padrão 3).

Duas fatias são compatíveis quando:

- são de **áreas** diferentes;
- **no máximo uma** tem mudança de dados (seção 8): migrations paralelas disputam ordem e esquema;
- **nenhuma é crítica**: fatia crítica roda sozinha, para ter toda a atenção e o advisor só para ela;
- **nenhuma altera entidade** que a outra usa na seção 4.

Na dúvida, não paralelize. Uma onda de uma fatia é sempre válida.

## Worktrees e slots

- Um worktree por fatia em `../<repo>-F07`, no branch `esteira/F07`, criado a partir do commit com as specs refinadas.
- Cada fatia recebe `ESTEIRA_SLOT` (1, 2, 3...). O `AGENTS.md` define como o slot vira porta de servidor, porta de ponta a ponta e prefixo de recurso, para que fatias paralelas não disputem nada.
- O banco de teste é compartilhado: o setup cria clones com prefixo único por execução e o banco modelo é identificado pelo hash das migrations, então worktrees com migrations diferentes não se atrapalham (ver `references/testes.md` da `spec-loop`).
- Dependências instaladas por worktree (`CMD_INSTALAR`). Gerenciador com cache compartilhado deixa isso rápido.

## Integração

Sempre uma fatia por vez, na ordem do `escopo.md`, conforme a fase C do `SKILL.md`. A ordem fixa torna a integração reproduzível: rodar de novo dá o mesmo resultado.

Depois de uma onda com mais de uma fatia, a suíte completa roda sempre. Cada fatia passou no próprio aceite, mas só a suíte completa mostra se duas fatias corretas sozinhas quebram juntas.

## Limites

O máximo de fatias paralelas vem da política. Mais paralelas significa mais custo simultâneo, mais chance de conflito na integração e mais aprendizado que chega atrasado. Três costuma ser o ponto de equilíbrio.
