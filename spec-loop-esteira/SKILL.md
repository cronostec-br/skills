---
name: "spec-loop-esteira"
description: "Implementa um sistema inteiro de forma autônoma sobre o /goal do Claude Code: cada fatia do método spec-loop vira um goal cujo critério de parada é o aceite dela (script determinístico mais verificador); fatias independentes rodam em paralelo em worktrees; entre uma onda e outra a esteira integra, aprende, atualiza domínio e próximas specs e segue até o sistema estar concluído, com percentual, estimativa, custo e retrospectiva. Use sempre que o usuário quiser rodar a esteira, implementar todas as fatias, transformar specs em goals, paralelizar fatias, executar o sistema de ponta a ponta, retomar uma esteira interrompida, ver progresso ou custo, ou configurar a execução autônoma, mesmo sem citar o nome da skill. Roda no Claude Code."
---

# Esteira de implementação

Segunda etapa do método spec-loop. O humano participou da entrevista (skill `spec-loop-entrevista`) e não participa mais. Formatos e regras vêm da skill `spec-loop`: leia o `SKILL.md` dela antes de agir.

## A ideia

A esteira é uma abstração do `/goal` do Claude Code, em três camadas:

- **Goal da fatia.** Cada fatia vira um `/goal` cuja condição é o aceite dela. O aceite tem duas metades: o `aceite.sh`, que confere mecanicamente o que não depende de julgamento, e o verificador, que julga o resto em sessão limpa. A sessão não termina antes das duas aprovarem.
- **Onda.** Fatias independentes rodam ao mesmo tempo, cada uma no seu git worktree. Regras de independência em `references/paralelismo.md`.
- **Laço do sistema.** O `esteira.sh` encadeia as ondas. Entre uma e outra, a integração aplica o que cada fatia ensinou e propaga para as próximas specs. O laço só termina com o sistema concluído.

**Sistema concluído:** toda fatia do `escopo.md` está `implementada` e a suíte completa passa, ou o que sobrou está `bloqueado` por algo que só o humano pode dar. Cada bloqueio sai com motivo e o que destrava.

## Regra principal

**A esteira nunca para para esperar o humano.** Toda dúvida termina resolvida (incremental), decidida e registrada (estrutural, via advisor e política) ou bloqueada e contornada. Detalhes em `references/aprendizado.md`.

## Peso proporcional ao tamanho

| Fatia | Implementação | Consultores | Verificação |
|---|---|---|---|
| P | a própria sessão do goal implementa | não | verificador simples |
| M | squad (dados, backend, frontend) | os listados na spec | verificador simples |
| G ou crítica | squad | os listados na spec | multilente (`references/multilente.md`) |

Em toda fatia, sem exceção: aceite determinístico e verificador em sessão limpa.

## Onde fica o estado

Tudo em `docs/esteira/` **da raiz do repositório principal**, nunca do worktree. O script exporta `ESTEIRA_RAIZ` com esse caminho; use-o sempre que ler ou escrever estado de dentro de um worktree.

- `progresso.json` e `progresso.md`: visão geral (só as fases A e C e o encerramento escrevem).
- `estado/F07.json`: estado de uma fatia (a fase B escreve o da sua fatia). Modelo em `assets/estado-fatia.exemplo.json`.
- `aprendizados/F07.md`: o que a fatia ensinou, escrito na fase B, aplicado na fase C.
- `goals/F07.md`: a condição do goal.
- `aceite.conf`: comandos que o `aceite.sh` usa.
- `logs/`: um log por invocação.

## As cinco invocações

### Preparação (uma vez)

1. Conferir o checklist "pronto para a esteira" do `escopo.md`. Faltou algo: `situacao: erro`, motivo, encerrar.
2. Árvore do git limpa, banco de teste de pé.
3. Copiar `assets/aceite.sh` para a raiz e escrever `docs/esteira/aceite.conf` a partir do `AGENTS.md`. Commit.
4. Criar `progresso.json` (modelo em `assets/`) com todas as fatias, tamanhos, áreas, dependências e os limites da política (paralelas, minutos e turnos por tamanho, orçamento). Criar `progresso.md`.

### Fase A: planejar a onda

1. Fatia com `estado/Fxx.json` em andamento e sem `aceita` (execução interrompida): remover o worktree dela, apagar o branch e voltar a fatia para `pronta`, somando 1 em `tentativas_goal`.
2. Montar a onda pelas regras de `references/paralelismo.md`. Nenhuma elegível: `onda: []` e terminar.
3. Para cada fatia da onda:
   - refinar a spec contra o `dominio.md` atual e as revisões que recebeu (nunca inventar número de exemplo; exemplo novo só derivado de regra existente, com o cálculo mostrado);
   - fatia M, G ou crítica: chamar os consultores listados e aplicar as recomendações;
   - status da spec `pronta`;
   - escrever `goals/F07.md` pelo modelo de `references/goal.md`.
4. Commit `onda N: specs refinadas`.
5. Para cada fatia: `git worktree add ../<repo>-F07 -b esteira/F07`, rodar `CMD_INSTALAR` no worktree, criar `estado/F07.json` com `commit_inicio`, worktree, `limite_minutos` e `limite_turnos` do tamanho, hora de início.
6. Gravar `onda` no `progresso.json` e atualizar `progresso.md`.

### Fase B: o goal da fatia (uma por fatia, em paralelo)

O script chama `claude -p "/goal <goals/F07.md>"` dentro do worktree, com `ESTEIRA_SLOT` definido (use-o para portas e nomes de recursos, conforme o `AGENTS.md`). Dentro do goal:

1. **Implementar**, com o peso da tabela acima. No squad: `dados` (seção 8), `backend` (seções 5 a 7), atualização do contrato no frontend, `frontend` (seção 9). Cada agente recebe só ponteiros e devolve até dez linhas.
2. **Não tocar documento compartilhado.** `dominio.md`, ADRs, `escopo.md` e outras specs não mudam na fase B: worktrees paralelos entrariam em conflito. Termo novo, invariante, decisão estrutural e qualquer outro aprendizado vão para `$ESTEIRA_RAIZ/docs/esteira/aprendizados/F07.md`, já classificados. O código pode usar o termo novo; o verificador lê esse arquivo como extensão do domínio. Sem aprendizado, o arquivo tem uma linha: `Sem aprendizado: <motivo>`.
3. **Verificar** com o subagente `verificador` (ou multilente), sem nada da conversa da implementação. Reprovou: o relatório volta a quem implementou a camada que falhou; na segunda reprovação, consultar o advisor antes de devolver; no limite da política, bloquear. Registrar cada reprovação (passo do roteiro e motivo) e o resultado final em `estado/F07.json`.
4. **Commit** `F07: <nome>` no branch do worktree.
5. **Aceite:** `./aceite.sh F07 --fase b`. Falhou: corrigir e repetir do passo que falhou.
6. Gravar `status: aceita` em `estado/F07.json`.
7. **Bloco de fechamento:** rodar de novo e mostrar na conversa a saída do `aceite.sh` e a última linha do relatório do verificador. O avaliador do `/goal` só enxerga a conversa.

### Fase C: integrar a onda

Para cada fatia da onda, **na ordem do `escopo.md`**, uma de cada vez:

1. Fatia sem `aceita`: o goal não terminou bem (limite de tempo, turnos ou erro). Somar 1 em `tentativas_goal`; com 2 tentativas, bloquear com o motivo tirado do log; senão, voltar para `pronta`. Remover o worktree e seguir para a próxima.
2. Guardar o hash atual e fazer `git merge --no-ff esteira/F07`. Conflito em arquivo gerado (contrato, lockfile): regenerar. Conflito em código: tentar resolver; não resolvendo, `git merge --abort`, voltar a fatia para `pronta` marcada `sozinha: true` (a próxima onda a roda isolada) e seguir.
3. Atualizar o contrato do frontend e rodar `./aceite.sh F07 --fase c --base <hash guardado>`. Falhou: reverter o merge com `git revert -m 1`, voltar a fatia para `pronta` com `sozinha: true`.
4. **Aplicar o aprendizado** de `aprendizados/F07.md` conforme `references/aprendizado.md`: domínio, ADRs numeradas agora, escopo. Conflito entre aprendizados de fatias da mesma onda é decisão estrutural.
5. **Propagar** para as specs ainda não implementadas.
6. Commit `F07: integração`, status `implementada` no `escopo.md`, na spec e no `progresso.json`, com duração, custo e tempo de testes. Remover worktree e branch.

Depois de integrar a onda: **suíte completa** se a onda teve mais de uma fatia, se alguma mexeu em migration, seed, fixture ou código compartilhado, ou se é a vez pela política. Falhou: descobrir pelos commits qual fatia quebrou e registrar fatia de correção no `escopo.md`. Correção de regressão é sempre permitida.

Por fim: somar custos, conferir o orçamento total da política (estourou: `situacao: orcamento_esgotado`), atualizar `progresso.md`, `resumo_curto`, e limpar `onda`.

### Encerramento

Quando a fase A não monta onda nenhuma:

1. Suíte completa. Falhou: fatia de correção e terminar (o laço volta à fase A).
2. Relatório final no `progresso.md`.
3. `docs/esteira/retrospectiva.md` pelo modelo de `references/retrospectiva.md`.
4. `situacao: concluida`.

## Advisor

Gatilhos e ritual em `references/advisor.md`. Vale para o orquestrador e para o squad. Sem advisor ativo, decidir só pela política e marcar "sem advisor".

## Referências

- `references/goal.md`: modelo da condição do goal.
- `references/paralelismo.md`: montagem da onda, worktrees, slots.
- `references/aprendizado.md`: classificação e propagação.
- `references/advisor.md`: gatilhos e ritual.
- `references/multilente.md`: verificação de fatia G ou crítica.
- `references/progresso.md`: percentual, estimativa, custo, formatos.
- `references/retrospectiva.md`: o que o encerramento entrega para melhorar o método.
- `references/execucao.md`: instalação, permissões, como rodar e retomar.

## Não fazer

- Perguntar ao humano.
- Mais de uma fatia por goal.
- Goal sem os critérios de aceite escritos nele.
- Dar a fatia por aceita sem `ACEITE OK` do script e aprovação do verificador.
- Tocar documento compartilhado na fase B.
- Escrever estado dentro do worktree em vez de `$ESTEIRA_RAIZ`.
- Integrar fora da ordem do `escopo.md`.
- Inventar exemplo numérico.
- Implementar item do não escopo.
- Decidir algo estrutural fora da política.
- Recriar o banco, ou rodar a suíte completa fora dos gatilhos.
- Reescrever histórico (use `revert`), fazer push ou deploy.
