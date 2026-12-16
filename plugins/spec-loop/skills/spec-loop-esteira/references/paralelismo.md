# Paralelismo

Fatias independentes rodam ao mesmo tempo. O ganho é tempo de relógio. O custo é que fatias da mesma onda não aprendem uma com a outra: o aprendizado de cada uma só chega às demais na integração. As regras abaixo existem para que isso quase nunca importe.

## Montar a onda

1. **Elegíveis:** status `pronta` ou `rascunho`, dependências todas `implementada`, nenhuma `bloqueada` ou `adiada` (as adiadas voltam como `pronta` na rodada final do encerramento, ver `autonomia.md`).
2. **Fatia marcada `sozinha: true`** (conflito ou falha de integração anterior) forma uma onda só dela, e vai primeiro.
3. Senão, pegar a primeira elegível na ordem do escopo (ver "Escopo, ordem e IDs" no `SKILL.md`) e acrescentar as seguintes compatíveis com **todas** as já escolhidas, até o máximo da política (padrão 3). Não parar na primeira incompatível: olhar todas as elegíveis.

Duas fatias são compatíveis quando:

- são de **áreas** diferentes;
- **não mexem nas mesmas tabelas** (seção 8). Tabelas disjuntas são compatíveis: migrations geradas em paralelo entram em ordem na integração, e conflito em schema ou migration gerada é arquivo gerado, que se regenera. Mesma tabela, ou dúvida sobre isso, não;
- **nenhuma altera entidade** que a outra usa na seção 4;
- **fatia crítica** segue a linha "Crítica em paralelo" da política: `não` (padrão, roda sozinha), `com não críticas` (pode dividir onda com fatias não críticas compatíveis, nunca com outra crítica) ou `sim`.

Na dúvida, não paralelize. Uma onda de uma fatia é sempre válida.

## Direto ou isolado

Worktree só existe para separar trabalho simultâneo. Sem simultaneidade, ele só custa: instalar dependências, links, merge entre cópias.

| Onda | Modo | Onde o goal trabalha |
|---|---|---|
| uma fatia | **direto** | raiz do workspace; cada projeto no branch `esteira/LA2612161430-07`, nos checkouts principais |
| mais de uma | **isolado** | `<workspace>/<nome>-esteira-LA2612161430-07/`, um worktree por projeto no branch `esteira/LA2612161430-07` |

Os dois modos têm o mesmo layout (projetos lado a lado, links para specs e referências), o mesmo branch e a mesma integração por merge. Só muda o lugar. `./esteira-worktree.sh criar LA2612161430-07 [--isolada]` não escolhe o modo: quem escolhe é a fase A, pelo tamanho da onda.

No modo isolado, o script clona as dependências da branch principal quando o lockfile é igual (cópia sob demanda do APFS, segundos) e só instala quando o lockfile mudou.

## Slots

- Cada fatia recebe `ESTEIRA_SLOT` (1, 2, 3...). O `AGENTS.md` define como o slot vira porta de servidor, porta de ponta a ponta e prefixo de recurso, para que fatias paralelas não disputem nada.
- Infra do Docker é compartilhada (um Postgres, um Redis); recursos por fatia levam o slot no prefixo.
- O banco de teste é compartilhado: o setup cria clones com prefixo único por execução e o banco modelo é identificado pelo hash das migrations, então fatias com migrations diferentes não se atrapalham (ver `references/testes.md` da `spec-loop`).

## Integração

Sempre uma fatia por vez, na ordem do escopo, conforme a fase C do `SKILL.md`. A ordem fixa torna a integração reproduzível.

Depois de uma onda com mais de uma fatia, a suíte completa roda sempre. Cada fatia passou no próprio aceite, mas só a suíte completa mostra se duas fatias corretas sozinhas quebram juntas.

## Limites

O máximo de fatias paralelas vem da política. Mais paralelas significa mais custo simultâneo, mais chance de conflito na integração e mais aprendizado que chega atrasado. Três costuma ser o ponto de equilíbrio.

## Onde está o tempo

Com fatias de tamanho parecido, o tempo de relógio é quase proporcional ao número de ondas. As duas regras que mais transformam a ordem em fila são "fatia crítica sozinha" e "mudança de dados". Se o `progresso.md` mostra quase só ondas de uma fatia, a retrospectiva deve dizer qual regra causou, para o humano decidir se afrouxa a política.
