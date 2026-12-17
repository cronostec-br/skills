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

## 2026-10-04 (4)

- Workspace com vários repositórios como modelo padrão: o repositório de specs é a raiz da esteira e os projetos de código ficam lado a lado na pasta-mãe. `aceite.conf` ganha `PROJETOS`, `REFERENCIAS`, `BRANCH_PRINCIPAL`, `CMD_CONTRATO`; `commit_inicio` e `base_integracao` passam a ter um hash por repositório; um commit `Fxx:` por projeto alterado. Motivo: os projetos do usuário sempre têm specs, API, frontend e design system em repositórios separados, e a versão anterior supunha um só.
- Worktree só em onda com mais de uma fatia (modo isolado). Fatia sozinha trabalha direto nos checkouts principais, no branch `esteira/Fxx` (modo direto). Novo `esteira-worktree.sh` cria e remove os dois modos de forma determinística, com stash em vez de reset e clone das dependências quando o lockfile é igual. Motivo: worktree sem paralelismo só custava instalação e merge.
- Redução de tempo: fase C e fase A da onda seguinte na mesma sessão; aceite com cache pela árvore de todos os projetos (o fechamento da fase B e a fase C sem a main ter andado não rodam tudo de novo); P e M sem squad; multilente e consultores só em fatia crítica; squad de G com frontend em paralelo ao backend; compatibilidade de onda por tabelas disjuntas em vez de "no máximo uma com dados"; política ganha "Crítica em paralelo". Motivo: na primeira execução real, a projeção de tempo era dominada por ondas de uma fatia e por sessões repetidas por fatia.
- Robustez: `esteira.pid` impede duas esteiras; fase A integra fatia `aceita` não integrada antes de planejar; `execucao.md` documenta a confiança das pastas de fatia (no `claude -p` a confiança da pasta-mãe não vale para subpastas e o `allow` é ignorado) e o teste prévio do `/goal`.
- Subagentes do goal só em primeiro plano. Motivo: na primeira execução real, o goal da F01 lançou `dados` e `frontend` em segundo plano e encerrou o turno; no `claude -p` o processo terminou e os agentes foram mortos em 6 minutos, sem o avaliador do `/goal` impedir.
- O `esteira.sh` impede sono, suspensão e bloqueio de tela enquanto roda (`caffeinate` ou `systemd-inhibit`, presos ao pid do laço). Motivo: pedido do usuário; goal interrompido por sono perde a tentativa.
- O `esteira.sh` retoma (`--resume`) a sessão do goal que sai limpa sem aceite, até 3 vezes, dentro do limite de tempo da fatia; só limite de tempo, erro ou retomadas esgotadas contam como tentativa. Motivo: a F01 perdeu uma das duas tentativas por saída precoce, não por falha.
- `esteira-worktree.sh remover` guarda em stash o que não foi commitado também no modo isolado, antes de remover o worktree.
- Pendência: o modelo de política em `spec-loop-entrevista/references/politica.md` ainda não tem a linha "Crítica em paralelo"; sem ela a esteira usa `não`.
- Sem link `docs` na raiz do workspace: documentos só no repositório de specs; a fase B lê `<sistema>-specs/docs/`. Motivo: pedido do usuário; o link fazia parecer uma segunda pasta de documentos. Pendência: os modelos do squad em `spec-loop-entrevista/assets/squad/` ainda citam `docs/` relativo.

## 2026-10-04 (5)

- Autonomia total do laço: nova `references/autonomia.md`. Nenhuma fase pede, sugere ou espera decisão humana; problema interno (reprovação, limite de turnos ou tempo, erro, ambiguidade de spec ou política) nunca bloqueia, sobe uma escada de escalonamento (forma sem contar reprovação, correção, replanejar com advisor, nova tentativa a partir do branch, quebrar, simplificar, adiar). Só fato externo sem dublê possível bloqueia, com `destrava_com` factual. Fim do laço: `concluida` ou `concluida_com_pendencias` (relatório, não pergunta). Motivo: na primeira execução real a F01, raiz de todas as dependências, foi bloqueada na 3ª reprovação por uma palavra no README já corrigida, com "humano decide (a) ou (b)", e a esteira encerrou com 0%.
- Trabalho nunca descartado: tentativa sem aceite vira commit WIP no branch, `remover --manter-branch`, e a próxima tentativa continua dele; `criar` calcula o `commit_inicio` pelo merge-base com a principal.
- `esteira.sh`: três ciclos sem avanço disparam uma sessão de diagnóstico do ambiente em vez de sair; só seis encerram com `erro`. Reconhece `concluida_com_pendencias`.
- Pendência: o modelo de política da `spec-loop-entrevista` ainda chama a linha de "Reprovações antes de bloquear"; a esteira a lê como "antes de escalar".

## 2026-10-15

- Freios e verificação em paralelo no fechamento da fase B: commit antes de verificar; numa mesma mensagem, `aceite.sh --sem-verificacao` (novo modo: tudo menos o passo 8, termina com `TESTES OK`, nunca `ACEITE OK`) e o verificador ou as lentes; aprovada, o aceite completo sai do cache. O verificador não roda mais a suíte, só um teste isolado quando precisa provar um exemplo. Motivo: na execução do MagiCRM (F60, F79, F80) cada lente rodava os mesmos testes ao mesmo tempo, no mesmo banco, de 7 a 17 min de testes por fatia só dentro dos verificadores, e o aceite rodava tudo de novo depois.
- Reverificação focada: depois de corrigir, o aceite e só as lentes que reprovaram, com o `verificacao_commit` (novo campo do estado) como base do diff; todas as lentes do zero só no degrau 2. Motivo: a F79 teve 12 chamadas de verificador, quase todas rodadas completas repetidas.
- `aceite.sh` passa a rodar o nível 2 (`CMD_TESTES_AFETADOS`, com o hash da base) e o ponta a ponta da fatia (`CMD_E2E_FATIA`, `E2E_DIR`), antes só cobertos pelo verificador, que na prática rodava arquivos soltos. Porta o ajuste do SIGPIPE no `git log | grep -q` (F73 do MagiCRM).
- Fase B nunca roda a suíte inteira (suíte completa, runner sem filtro, todos os ponta a ponta): é só da fase C, que já a roda depois de integrar. Motivo: no MagiCRM as fatias G rodavam a suíte no goal (de 4 a 12 min: F79 11,5, F60 12,5) e a fase C a rodava de novo.
- `progresso.md` com só as 3 últimas ondas em texto; as anteriores vão para `progresso-historico.md`. Motivo: no MagiCRM chegou a 285 KB, lido e reescrito de 5 a 10 vezes por ciclo da fase C.

## 2026-12-16

- Plano lido de várias tabelas: a legada do `escopo.md` e uma por funcionalidade em `docs/escopo/`, na ordem do momento do prefixo. A fase A acrescenta ao `progresso.json` as fatias de funcionalidades especificadas depois da preparação.
- Fatia criada pela esteira (correção de regressão, partes de uma quebra a partir da segunda) recebe o próximo número livre do prefixo da fatia de origem; a primeira parte de uma quebra mantém o ID. ADR e invariante criadas na integração usam o prefixo da fatia.
- `aceite.sh` e `esteira-worktree.sh` aceitam o ID novo (`LA2612161430-07`) e o legado (`F07`) e recusam qualquer outro. O teste de um exemplo exige borda à esquerda do ID, e a checagem de testes de outras fatias reconhece os dois formatos.

## 2026-12-17

- `aceite.sh`: testes da fatia por arquivo (`CMD_TESTES_ARQUIVOS`); reprova teste pulado ou focado acrescentado, asserção de teste de outra fatia alterada sem "Substitui" (spec ou `[substitui]` no aprendizado), invariante da seção 4 sem teste com o ID dela, tela na seção 9 sem ponta a ponta, e verificação aprovada em commit diferente do HEAD (`verificacao_aprovada_commit`). Grava o tempo de cada etapa em `logs/tempos.tsv`. Motivo: checagens mecânicas que só o verificador pegava custavam uma rodada inteira de verificação; e um commit depois da aprovação passava sem ninguém ver.
- `suite.sh` novo: suíte completa uma vez por árvore. A fase C e o encerramento rodavam a suíte duas vezes sobre o mesmo código.
- `esteira.sh`: reabre sistema `concluida` para funcionalidade especificada depois (antes saía sem olhar); o encerramento roda na sessão da fase C quando não há próxima onda (uma sessão fria a menos); tempo de cada sessão em `logs/tempos.tsv`.
- Fase A confere "Encaixe no código" e "Substitui" contra o código atual. Fase B testa só os arquivos da fatia e não roda à mão o que o aceite roda. Fase C aplica `[substitui]` na spec e atualiza o "Mapa do código".
- Retrospectiva ganha "Onde foi o tempo", lida do `tempos.tsv`.
- Resolvidas as pendências de 2026-10-04 (4) e (5): a política da entrevista tem "Crítica em paralelo" e "Reprovações antes de escalar", e os agentes do squad citam `<sistema>-specs/docs/`.
