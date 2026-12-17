---
name: "spec-loop-esteira"
description: "Implementa um sistema inteiro de forma autônoma sobre o /goal do Claude Code: cada fatia do método spec-loop vira um goal cujo critério de parada é o aceite dela (script determinístico mais verificador); fatias independentes rodam em paralelo em worktrees; entre uma onda e outra a esteira integra, aprende, atualiza domínio e próximas specs e segue até o sistema estar concluído, com percentual, estimativa, custo e retrospectiva. Funciona com vários repositórios (specs, API, frontend) lado a lado. Use sempre que o usuário quiser rodar a esteira, implementar todas as fatias, transformar specs em goals, paralelizar fatias, executar o sistema de ponta a ponta, retomar uma esteira interrompida, ver progresso ou custo, ou configurar a execução autônoma, mesmo sem citar o nome da skill. Roda no Claude Code."
---

# Esteira de implementação

Segunda etapa do método spec-loop. O humano participou da entrevista (skill `spec-loop-entrevista`) e não participa mais. Formatos e regras vêm da skill `spec-loop`: leia o `SKILL.md` dela antes de agir.

## A ideia

A esteira é uma abstração do `/goal` do Claude Code, em três camadas:

- **Goal da fatia.** Cada fatia vira um `/goal` cuja condição é o aceite dela. O aceite tem duas metades: o `aceite.sh`, que confere mecanicamente o que não depende de julgamento, e o verificador, que julga o resto em sessão limpa. A sessão não termina antes das duas aprovarem.
- **Onda.** Fatias independentes rodam ao mesmo tempo. Só elas ganham worktree; fatia sozinha trabalha direto nos checkouts. Regras em `references/paralelismo.md`.
- **Máquina acordada.** O `esteira.sh` mantém o computador sem sono e sem bloqueio de tela durante o laço inteiro (`execucao.md`); quem rodar a esteira por outro meio precisa garantir o mesmo.
- **Laço do sistema.** O `esteira.sh` encadeia as ondas. A integração de uma onda aplica o que cada fatia ensinou, propaga para as próximas specs e, na mesma sessão, planeja a onda seguinte. O laço só termina com o sistema concluído.

**Sistema concluído:** toda fatia do escopo (das funcionalidades prontas para a esteira) está `implementada` e a suíte completa passa (`concluida`), ou o que sobrou, depois da rodada final, está `adiada` ou `bloqueada` por fato externo (`concluida_com_pendencias`), com relatório. Ver `references/autonomia.md`.

## Regra principal

**A implementação em laço é 100% autônoma.** Nenhuma fase pede, sugere ou espera decisão humana. O agente decide sozinho; quando a dúvida pesa, valida com o advisor; a política é o limite. Toda dúvida termina resolvida (incremental), decidida e registrada (estrutural, via advisor e política) ou contornada.

- **Problema interno nunca bloqueia a fatia.** Reprovação, limite de turnos ou tempo, erro, ambiguidade de spec ou de política: sobe a escada de escalonamento de `references/autonomia.md` (corrigir, replanejar, nova tentativa a partir do branch, quebrar, simplificar, adiar).
- **Só fato externo bloqueia**, e só quando nem o dublê da política nem um recorte resolvem. O `destrava_com` é um fato ("credencial X"), nunca uma escolha a fazer.
- Duas opções? Escolha uma (a da política; senão, a mais simples; senão, a do advisor), registre a descartada e siga.

Detalhes em `references/autonomia.md` e `references/aprendizado.md`.

## Escopo, ordem e IDs

O plano vem de várias tabelas: a tabela legada do `docs/escopo.md`, se existir, e uma por funcionalidade em `docs/escopo/<prefixo>-<nome>.md`. **A ordem do escopo** é a da seção "Identificadores" da `spec-loop`: a tabela legada primeiro, depois as funcionalidades pelo momento do prefixo (do mais antigo para o mais novo), e dentro de cada uma a ordem das linhas. Toda menção a "ordem do escopo" nesta skill é essa.

- O ID da fatia vem do escopo e nunca é inventado nem renumerado. Fatia que a esteira cria recebe o próximo número livre **do prefixo da fatia de origem** e entra no arquivo de escopo dela, logo abaixo da origem: a correção de regressão, e as partes de uma quebra a partir da segunda (a primeira mantém o ID, o branch e os testes da original). Origem com ID legado (`F07`): próximo `F` livre na tabela legada.
- ADR e invariante criadas pela esteira usam o prefixo da fatia que as originou: `ADR-<prefixo>-NN`, `INV-<prefixo>-NN`, próximo número livre daquele prefixo.
- Nos exemplos desta skill, `LA2612161430-07` representa qualquer ID de fatia, novo ou legado.

## Workspace

O método supõe vários repositórios lado a lado numa pasta, o **workspace** (ver `spec-loop`: domínio, escopo, ADRs e specs ficam num repositório de documentação compartilhado):

```
meu-sistema/                       workspace (confiável no Claude Code)
  meu-sistema-specs/               raiz da esteira: docs/, docs/esteira/, aceite.sh, esteira.sh,
                                   esteira-worktree.sh, .claude/ (settings e squad)
  meu-sistema-api/                 projeto de código
  meu-sistema-frontend/            projeto de código
  meu-sistema-design-system/       referência, só leitura
  .claude, aceite.sh, CLAUDE.md   links para o repositório de specs (criados pela preparação)
```

- `docs/esteira/aceite.conf` diz quais pastas são **projetos** (recebem branch, commit, merge, testes) e quais são **referências** (só leitura), e os comandos de cada etapa.
- A fatia **direta** (onda de uma fatia, o caso comum) trabalha nos checkouts principais, no branch `esteira/LA2612161430-07` de cada projeto, com o goal rodando na raiz do workspace. Sem worktree, sem reinstalar dependências.
- A fatia **isolada** (onda com mais de uma fatia) trabalha em `<workspace>/<nome>-esteira-LA2612161430-07/`, uma pasta com um worktree de cada projeto no branch `esteira/LA2612161430-07` e links para o repositório de specs, as referências, `.claude` e `aceite.sh`. O layout é o mesmo da raiz do workspace, então caminhos como `../meu-sistema-api/openapi.json` funcionam igual.
- `./esteira-worktree.sh criar LA2612161430-07 [--isolada]` e `./esteira-worktree.sh remover LA2612161430-07` fazem isso de forma determinística. Nunca criar ou remover worktree à mão.
- Documentos só existem no repositório de specs. As fases A e C rodam dentro dele (`docs/...`); a fase B roda na raiz do workspace ou na pasta da fatia e lê `<sistema>-specs/docs/...`. Os agentes do squad citam esse caminho.
- Um commit por projeto alterado, sempre com a mensagem `LA2612161430-07: <nome>`. O repositório de specs só recebe commit nas fases A e C.

## Peso proporcional ao tamanho

| Fatia | Implementação | Consultores (fase A) | Verificação |
|---|---|---|---|
| P | a própria sessão do goal | não | verificador simples |
| M | a própria sessão do goal | não | verificador simples |
| G | squad, com frontend em paralelo ao backend assim que o contrato existe | não | verificador simples |
| crítica (qualquer tamanho) | squad se G, senão a própria sessão | os listados na spec | multilente (`references/multilente.md`) |

Em toda fatia, sem exceção: aceite determinístico e verificador em sessão limpa. Cada passagem de bastão entre agentes custa uma releitura de contexto; por isso o squad só entra quando o tamanho compensa.

## Onde fica o estado

Tudo em `docs/esteira/` **do repositório de specs**, nunca dentro de projeto ou worktree. O script exporta `ESTEIRA_RAIZ` com o caminho do repositório de specs; use-o sempre que ler ou escrever estado.

- `progresso.json` e `progresso.md`: visão geral (só preparação, fases A e C e encerramento escrevem).
- `estado/LA2612161430-07.json`: estado de uma fatia (a fase B escreve o da sua fatia). Modelo em `assets/estado-fatia.exemplo.json`.
- `aprendizados/LA2612161430-07.md`: o que a fatia ensinou, escrito na fase B, aplicado na fase C.
- `goals/LA2612161430-07.md`: a condição do goal.
- `aceite.conf`: projetos, referências e comandos.
- `workspace.md`: o `CLAUDE.md` do workspace (layout e regras curtas para quem trabalha nele).
- `logs/` e `cache/`: fora do git. `logs/tempos.tsv` tem o tempo de cada sessão e de cada etapa de teste, escrito pelos scripts; é a fonte da seção de tempo da retrospectiva.

## As invocações

### Preparação (uma vez)

1. Conferir o checklist "pronto para a esteira" do `docs/escopo.md` e de cada arquivo de `docs/escopo/`. Funcionalidade com o checklist dela incompleto (outra pessoa ainda especificando) fica de fora desta execução, sem erro: registrar no `progresso.md`. Item que só o humano resolve faltando no `docs/escopo.md`, ou nenhuma funcionalidade pronta: `situacao: erro`, motivo, encerrar. Item que a primeira fatia resolve (comandos que ela cria) ou que a política cobre (dado sintético) não impede: registrar no `progresso.md`.
2. Árvores do git limpas em todos os repositórios, Docker ou banco de teste de pé quando já existirem.
3. Copiar `assets/aceite.sh`, `assets/suite.sh`, `assets/esteira.sh` e `assets/esteira-worktree.sh` para a raiz do repositório de specs (preparação de versão anterior sem `suite.sh`: copiar agora). Escrever `docs/esteira/aceite.conf` a partir dos `AGENTS.md` dos projetos e `docs/esteira/workspace.md` a partir de `assets/workspace.exemplo.md`. Copiar o squad para `.claude/agents/` e escrever `.claude/settings.json` (`assets/claude-settings.exemplo.json`). Pôr `docs/esteira/logs/` e `docs/esteira/cache/` no `.gitignore`. Rodar `./esteira-worktree.sh links`. Commit.
4. Criar `progresso.json` (modelo em `assets/`) com todas as fatias de todas as tabelas, na ordem do escopo, tamanhos, áreas, críticas, dependências, os limites da política (paralelas, crítica em paralelo, minutos e turnos por tamanho, orçamento) e os modelos (`modelo`, `modelo_advisor`). Criar `progresso.md`.
5. Pastas de fatia isolada precisam ser confiáveis no Claude Code (`execucao.md`).

### Fase A: planejar a onda

1. **Retomada.** Fatia com `estado/<id>.json` `aceita` e não integrada: integrá-la agora, pelos passos da fase C, antes de planejar. Fatia em andamento sem `aceita` (execução interrompida): commit WIP no branch, `./esteira-worktree.sh remover <id> --manter-branch`, voltar a fatia para `pronta` e somar 1 em `tentativas_goal`. Fatia `bloqueada` por motivo interno (estado de versões antigas da skill): voltar para `pronta` no degrau certo da escada. Fatia com branch `esteira/<id>` existente: a próxima tentativa continua dele, e o `commit_inicio` do estado é o original (o da branch principal), nunca o do branch.
2. **Funcionalidades novas.** Fatia de algum arquivo de `docs/escopo/` que não está no `progresso.json` (alguém especificou outra funcionalidade depois da preparação): acrescentá-la, na ordem do escopo, com tamanho, área, crítica e dependências. Funcionalidade com o checklist "pronto para a esteira" incompleto continua de fora até o checklist fechar: não entra no percentual nem impede o sistema de ser concluído; registrar no `progresso.md`.
3. Onda já planejada (todas as fatias de `onda` com estado e goal prontos): nada a fazer, terminar.
4. Montar a onda pelas regras de `references/paralelismo.md`. Nenhuma elegível: `onda: []` e terminar.
5. Para cada fatia da onda:
   - refinar a spec contra o `dominio.md` atual e as revisões que recebeu (nunca inventar número de exemplo; exemplo novo só derivado de regra existente, com o cálculo mostrado);
   - sistema com código: conferir o "Encaixe no código" da seção 2 contra o código atual (fatias integradas desde a entrevista podem ter mudado arquivos) e completar o que faltar; a linha "Substitui" lista os exemplos de outras fatias que esta muda, achados nos testes existentes;
   - fatia crítica: chamar os consultores listados e aplicar as recomendações;
   - status da spec `pronta`;
   - escrever `goals/LA2612161430-07.md` pelo modelo de `references/goal.md`.
6. Commit `onda N: specs refinadas` no repositório de specs.
7. Para cada fatia: `./esteira-worktree.sh criar LA2612161430-07` (onda de uma fatia) ou `./esteira-worktree.sh criar LA2612161430-07 --isolada` (onda com mais). A saída é um JSON com `pasta`, `isolada` e `commit_inicio` (um hash por repositório). Criar `estado/LA2612161430-07.json` com esses campos, `worktree` igual a `pasta`, `branch`, `limite_minutos` e `limite_turnos` do tamanho, hora de início.
8. Gravar `onda` e somar 1 em `ciclo` no `progresso.json`; atualizar `progresso.md`.

### Fase B: o goal da fatia (uma por fatia, em paralelo)

O script chama `claude -p "/goal <goals/LA2612161430-07.md>"` na `pasta` da fatia, com `ESTEIRA_SLOT` definido (use-o para portas e nomes de recursos, conforme o `AGENTS.md`). Dentro do goal:

1. **Implementar**, com o peso da tabela acima, lendo o `AGENTS.md` de cada projeto que alterar. No squad: `dados` (seção 8), `backend` (seções 5 a 7) e, assim que o contrato estiver gerado, `frontend` (seção 9) em paralelo ao resto do backend. Cada agente recebe só ponteiros e devolve até dez linhas.
   **Subagentes sempre em primeiro plano** (nunca `run_in_background`). Para paralelizar, várias chamadas na mesma mensagem, que bloqueiam até todas voltarem. O goal roda em `claude -p`: quando um turno termina esperando tarefa em segundo plano, o processo encerra e mata os agentes, e a fatia perde a tentativa.
2. **Testes durante a implementação:** os arquivos de teste da fatia, passados ao runner (o `test:fatia` do `AGENTS.md`; nunca filtrar só pelo nome, que carrega o projeto inteiro), e os afetados quando mexer em código compartilhado. Lint, typecheck, afetados desde a base e ponta a ponta são do `aceite.sh`, uma vez, no fechamento: não rodar à mão antes. **A fase B nunca roda a suíte inteira** (`CMD_SUITE_COMPLETA`, o runner de testes sem filtro, todos os ponta a ponta): a fase C já roda a suíte completa depois de integrar, e regressão achada lá vira fatia de correção. Rodar nas duas custava de 5 a 12 min por fatia G. Exceção só quando a spec ou o `workspace.md` pedem um conjunto maior por um motivo que a suíte da fase C não cobre.
3. **Não tocar documento compartilhado.** Nada no repositório de specs muda na fase B, exceto `estado/LA2612161430-07.json` e `aprendizados/LA2612161430-07.md` em `$ESTEIRA_RAIZ/docs/esteira/`, sem commit. Referências também não mudam. Termo novo, invariante, decisão estrutural e qualquer outro aprendizado vão para o arquivo de aprendizado, já classificados. O código pode usar o termo novo; o verificador lê esse arquivo como extensão do domínio. Sem aprendizado, o arquivo tem uma linha: `Sem aprendizado: <motivo>`.
4. **Commit** `LA2612161430-07: <nome>` em cada projeto alterado, no branch `esteira/LA2612161430-07`, **antes** de verificar: o verificador lê o diff commitado, e o cache do `aceite.sh`, que só grava com árvore limpa, vale para o fechamento.
5. **Freios e verificação juntos.** Numa mesma mensagem, em primeiro plano, duas frentes: `./aceite.sh LA2612161430-07 --fase b --sem-verificacao` (testes da fatia, testes afetados desde a base, lint, typecheck, ponta a ponta da fatia e as conferências mecânicas; termina com `TESTES OK`, nunca com `ACEITE OK`) e o subagente `verificador` (ou as lentes da multilente), sem nada da conversa da implementação, com o `commit_inicio` de cada projeto para ler os diffs. **O verificador não roda a suíte**: os freios são do aceite, e o verificador só roda um teste isolado quando precisa provar um exemplo ou uma invariante. O tempo da etapa é o maior dos dois, não a soma.
6. **Consolidar.** Freio falhou ou verificação reprovou: seguir a escada de `references/autonomia.md`. Falha só de forma (texto, nome, README, comentário) se corrige e reverifica sem contar como reprovação; reprovação de comportamento volta a quem implementou a camada, com advisor na segunda; no limite da política, replanejar com o advisor e verificar de novo do zero (degrau 2), **nunca bloquear**. Depois de corrigir: commit, gravar em `estado/LA2612161430-07.json` o `verificacao_commit` (o commit verificado, por projeto) e repetir o passo 5 com o aceite e **só a lente que reprovou**, olhando `verificacao_commit..HEAD` e os itens reprovados; o aceite cobre o resto de forma mecânica. Só o degrau 2 volta a todas as lentes. Registrar cada reprovação (passo do roteiro, motivo, se é de forma ou de comportamento) e o degrau em `estado/LA2612161430-07.json`.
7. **Aceite:** aprovada, gravar `verificacao: APROVADA` e `verificacao_aprovada_commit` (o HEAD de cada projeto afetado, o mesmo que o verificador leu) e rodar `./aceite.sh LA2612161430-07 --fase b`. A árvore é a dos freios, então os testes saem do cache em segundos e o script imprime `ACEITE OK`. Falhou: corrigir e voltar ao passo 5. Qualquer commit depois da aprovação, mesmo de forma, invalida a aprovação: o aceite reprova até a reverificação do que mudou.
8. Gravar `status: aceita` em `estado/LA2612161430-07.json`.
9. **Bloco de fechamento:** rodar de novo e mostrar na conversa a saída do `aceite.sh` (o cache torna isso imediato quando nada mudou) e a última linha do relatório do verificador. O avaliador do `/goal` só enxerga a conversa.

### Fase C: integrar a onda (e planejar a próxima)

Roda no repositório de specs; os projetos estão em `..`. Para cada fatia da onda, **na ordem do escopo**, uma de cada vez:

1. Fatia sem `aceita`: o goal não terminou bem (`fim_goal` no estado: limite de tempo, erro, ou saída sem aceite depois de 3 retomadas; o script já retoma sozinho a sessão que sai limpa cedo demais). Commit `LA2612161430-07: WIP, tentativa N` em cada projeto com alteração, no branch da fatia. `./esteira-worktree.sh remover LA2612161430-07 --manter-branch`. Somar 1 em `tentativas_goal` e subir a escada de `references/autonomia.md`: 1 tentativa, nova tentativa a partir do branch, com o plano do advisor no goal; 2 tentativas, quebrar a fatia; depois, simplificar; por último, `adiada`. **Nunca `bloqueada` por motivo interno.** Seguir para a próxima.
2. Gravar em `estado/LA2612161430-07.json` o `base_integracao`: o hash atual da branch principal de cada projeto. Fatia direta: antes, `git checkout <principal>` em cada projeto.
3. Merge em cada projeto com commits no branch: `git -C ../<projeto> merge --no-ff esteira/LA2612161430-07`. Conflito em arquivo gerado (contrato, lockfile, migration gerada): regenerar. Conflito em código: tentar resolver; não resolvendo, `merge --abort` e `git revert -m 1` nos projetos em que o merge já entrou (a fatia nunca fica meio integrada), voltar a fatia para `pronta` marcada `sozinha: true` e seguir.
4. Instalar dependências nos checkouts principais se o lockfile mudou; `CMD_CONTRATO` se houver, commitando se mudou. Rodar `./aceite.sh LA2612161430-07 --fase c`. Quando a branch principal não andou desde o `commit_inicio` (sempre, na fatia direta), a árvore integrada é a mesma da fase B e o aceite sai do cache em segundos. Falhou: `git revert -m 1` do merge em cada projeto, regenerar o contrato, fatia para `pronta` com `sozinha: true`.
5. **Aplicar o aprendizado** de `aprendizados/LA2612161430-07.md` conforme `references/aprendizado.md`: domínio, ADRs com ID agora (`ADR-<prefixo>-NN`), escopo, itens `[substitui]` na linha "Substitui" da spec e, se a fatia criou módulo ou pasta nova, uma linha no "Mapa do código" do `AGENTS.md` do projeto (commit `LA2612161430-07: mapa` no projeto). Conflito entre aprendizados de fatias da mesma onda é decisão estrutural.
6. **Propagar** para as specs ainda não implementadas.
7. Commit `LA2612161430-07: integração` no repositório de specs, status `implementada` na tabela de escopo da fatia, na spec e no `progresso.json`, com duração, custo e tempo de testes. `./esteira-worktree.sh remover LA2612161430-07`.

Depois de integrar a onda: **suíte completa** (`./suite.sh`, que roda `CMD_SUITE_COMPLETA` em cada projeto e guarda o resultado pela árvore; é o único lugar da esteira onde ela roda, e pode rodar enquanto o aprendizado é aplicado, desde que a sessão espere o resultado antes de terminar) se a onda teve mais de uma fatia, se alguma mexeu em migration, seed, fixture ou código compartilhado, ou se é a vez pela política. Falhou: descobrir pelos commits qual fatia quebrou e registrar fatia de correção no escopo dela, com o próximo ID do prefixo dela. Correção de regressão é sempre permitida.

Por fim: somar custos, conferir o orçamento total da política (estourou: `situacao: orcamento_esgotado`), atualizar `progresso.md` (só as 3 últimas ondas em texto; as anteriores vão para `progresso-historico.md`, ver `references/progresso.md`), `resumo_curto`, limpar `onda` e **executar a fase A na mesma sessão**: o domínio, o escopo e o aprendizado recém-aplicado já estão no contexto, e uma sessão nova gastaria minutos relendo tudo. Se a fase A não montar onda nenhuma, o encerramento também roda nesta sessão.

### Encerramento

Quando a fase A não monta onda nenhuma:

1. Fatias `adiada` que ainda não tiveram a rodada final: voltar para `pronta`, marcadas `rodada_final: true`, e terminar (o laço volta à fase A com todo o aprendizado acumulado).
2. `./suite.sh`. Se a fase C acabou de testar a mesma árvore, sai do cache em segundos. Falhou: fatia de correção e terminar (o laço volta à fase A).
3. Relatório final no `progresso.md`, com cada pendência (adiada ou bloqueada por fato externo), o histórico da escada e o fato que falta.
4. `docs/esteira/retrospectiva.md` pelo modelo de `references/retrospectiva.md`.
5. `situacao: concluida`, ou `concluida_com_pendencias` se sobrou fatia adiada ou bloqueada.

### Reabertura

Sistema `concluida` ou `concluida_com_pendencias` e funcionalidade nova especificada depois: rodar `./esteira.sh` de novo. O script volta a situação para `em_andamento` e roda a fase A, que acrescenta as fatias novas (passo 2) e segue o laço normal, com o encerramento no fim. Sem funcionalidade nova pronta, a situação anterior volta e o script sai sem sessão de encerramento nem suíte. A retrospectiva da execução nova é acrescentada no topo da `retrospectiva.md`, com a data.

## Advisor

Gatilhos e ritual em `references/advisor.md`. Vale para o orquestrador e para o squad. Sem advisor ativo, decidir só pela política e marcar "sem advisor".

## Referências

- `references/goal.md`: modelo da condição do goal.
- `references/paralelismo.md`: montagem da onda, modo direto e isolado, slots.
- `references/aprendizado.md`: classificação e propagação.
- `references/advisor.md`: gatilhos e ritual.
- `references/multilente.md`: verificação de fatia crítica.
- `references/progresso.md`: percentual, estimativa, custo, formatos.
- `references/retrospectiva.md`: o que o encerramento entrega para melhorar o método.
- `references/autonomia.md`: escada de escalonamento, o que é interno e externo, fim do laço.
- `references/execucao.md`: instalação, confiança das pastas, permissões, como rodar e retomar.

## Não fazer

- Perguntar ao humano, pedir validação, ou escrever "humano decide" e "aguardando decisão" em qualquer arquivo.
- Bloquear fatia por motivo interno (reprovação, limite, erro, ambiguidade).
- Descartar o trabalho de uma tentativa: o branch é preservado com commit WIP.
- Mais de uma fatia por goal.
- Subagente ou comando em segundo plano dentro do goal, ou terminar turno com "volto quando terminarem".
- Goal sem os critérios de aceite escritos nele.
- Dar a fatia por aceita sem `ACEITE OK` do script e aprovação do verificador.
- Verificador rodando a suíte, os ponta a ponta ou `--changed`, ou freios e verificação em sequência: os freios são do `aceite.sh --sem-verificacao`, na mesma mensagem que o verificador.
- Reverificar todas as lentes do zero fora do degrau 2.
- Criar worktree para onda de uma fatia, ou criar e remover worktree sem o `esteira-worktree.sh`.
- Tocar documento compartilhado ou referência na fase B.
- Escrever estado dentro de projeto ou worktree em vez de `$ESTEIRA_RAIZ`.
- Integrar fora da ordem do escopo, ou deixar fatia integrada em só parte dos projetos.
- Inventar exemplo numérico.
- Implementar item do não escopo.
- Decidir algo estrutural fora da política.
- Recriar o banco, ou rodar a suíte completa fora dos gatilhos, ou na fase B.
- Rodar os testes da fatia filtrando só pelo nome, ou rodar à mão na fase B o que o `aceite.sh` roda.
- Commit depois da aprovação do verificador sem reverificar o que mudou.
- Rodar a suíte completa fora do `suite.sh`.
- Deixar o `progresso.md` crescer com o histórico de todas as ondas.
- Reescrever histórico (use `revert`), `reset --hard`, push ou deploy. Para limpar checkout, `git stash -u`.
