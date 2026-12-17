# Execução

## Instalar

- As três skills (`spec-loop`, `spec-loop-entrevista`, `spec-loop-esteira`) instaladas no Claude Code (plugin, pasta de usuário ou `.claude/skills/` do repositório de specs). Uma cópia só de cada: duas skills com o mesmo nome deixam o prompt "Use a skill spec-loop-esteira" ambíguo.
- Workspace: o repositório de specs e os projetos clonados lado a lado na mesma pasta, cada um na branch principal, árvore limpa.
- A preparação copia `esteira.sh`, `aceite.sh`, `suite.sh` e `esteira-worktree.sh` para a raiz do repositório de specs, escreve `.claude/settings.json` (de `assets/claude-settings.exemplo.json`, ajustado à stack; as regras de `deny` valem mesmo em modo auto), copia o squad para `.claude/agents/` e cria os links na raiz do workspace.

## Requisitos

- Claude Code com `/goal` (v2.1.139 ou posterior) e advisor no modo não interativo (`--advisor`).
- **Pastas confiáveis.** O `/goal` é um hook de parada; em pasta não confiável o Claude Code ignora o `permissions.allow` do `.claude/settings.json` e, no modo não interativo, nega escrita sem perguntar. Confiar numa pasta **não** vale para as subpastas no `claude -p`. Precisam estar confiáveis:
  - a raiz do workspace e o repositório de specs (abra o Claude Code uma vez em cada e aceite);
  - as pastas de fatia isolada, `<workspace>/<nome>-esteira-Fxx`. Os nomes são previsíveis; registre-as de antemão no `~/.claude.json` (faça backup antes):
    ```bash
    WS=/caminho/do/workspace; N=meu-sistema
    jq --arg ws "$WS" --arg n "$N" 'reduce range(1;100) as $i (.;
      .projects["\($ws)/\($n)-esteira-F\($i|tostring|if length<2 then "0"+. else . end)"] += {hasTrustDialogAccepted: true})' \
      ~/.claude.json > /tmp/cj && cp /tmp/cj ~/.claude.json
    ```
    Com IDs de funcionalidade (`LA2612161430-07`), registre as pastas de cada prefixo quando a funcionalidade for especificada, trocando o nome da pasta por `"\($ws)/\($n)-esteira-LA2612161430-\($i|tostring|if length<2 then "0"+. else . end)"`.
- Modo `auto` depende do modelo: confira no log (`"permissionMode":"auto"` na linha `init`). Se cair em `default`, o que não estiver no `allow` é negado.
- Advisor exige a API da Anthropic. Variáveis que desligam a busca de feature flags (como `DISABLE_TELEMETRY`) desligam o advisor em silêncio; o script avisa.
- `jq`, `git` com suporte a worktree e `timeout` (no macOS, `gtimeout`, do pacote coreutils). Sem ele, o limite de tempo por fatia não é aplicado.
- **Sem sono.** O `esteira.sh` impede suspensão, sono por ociosidade e bloqueio de tela enquanto roda (`caffeinate -dimsu` no macOS, `systemd-inhibit` no Linux) e solta ao terminar. Limites que nenhum dos dois contorna: no macOS, fechar a tampa na bateria suspende mesmo assim (deixe na tomada ou com monitor externo); política corporativa (MDM) de bloqueio pode prevalecer. `ESTEIRA_PERMITIR_SONO=1` desliga a trava.
- Docker de pé (banco de teste, filas), aceitando conexões suficientes para as fatias paralelas.
- O `AGENTS.md` de cada projeto diz como `ESTEIRA_SLOT` vira porta e prefixo de recurso. Sem isso, fatias paralelas disputam porta.

## Rodar

Teste antes, barato: numa pasta de fatia de teste (`./esteira-worktree.sh criar FTESTE --isolada`), rode um `claude -p "/goal crie um arquivo e mostre o cat"` com o modelo e o modo de permissão da esteira; confira que o arquivo existe e remova (`./esteira-worktree.sh remover FTESTE`).

A esteira roda horas. Rode desacoplada do terminal:

```bash
cd meu-sistema-specs
nohup ./esteira.sh > docs/esteira/logs/esteira.out 2>&1 < /dev/null & disown
```

| Variável | Padrão | Para quê |
|---|---|---|
| `ESTEIRA_MODELO` | `modelo` do `progresso.json`, senão `sonnet` | Modelo principal, do orquestrador e do squad |
| `ESTEIRA_ADVISOR` | `modelo_advisor` do `progresso.json`, senão `opus` | Advisor; no mesmo nível ou acima do principal |
| `ESTEIRA_PERMISSAO` | `auto` | O `/goal` só roda sem ninguém olhando em modo auto; alternativa: `acceptEdits` com todos os comandos liberados no `settings.json` |
| `ESTEIRA_MAX_CICLOS` | `100` | Teto de segurança do laço |

Paralelismo, crítica em paralelo, limites de tempo e turnos por tamanho e orçamento vêm da `docs/politica-esteira.md`, não de variável. A preparação copia os números para `progresso.json`.

A esteira faz commits, branches e merges locais em todos os repositórios do workspace e nunca faz push.

## Acompanhar

- `docs/esteira/progresso.md`: percentual, onda atual, estimativa, custo.
- `docs/esteira/logs/tempos.tsv`: data, fatia, etapa, rótulo, segundos e resultado de cada sessão, teste do aceite e suíte. `sort -t$'\t' -k5 -n -r docs/esteira/logs/tempos.tsv | head` mostra onde o tempo foi.
- `docs/esteira/logs/`: um log por invocação (`goal-LA2612161430-07.log`, `fase-a-...log`, `ciclo3-fase-c.log`...), em JSON por linha; `esteira.out` tem uma linha por onda.

## Interromper e retomar

`kill $(cat docs/esteira/esteira.pid)` para o laço; o goal em andamento termina sozinho ou no limite de tempo. Rodar `./esteira.sh` de novo retoma: a fase A integra o que ficou `aceita`, desmonta o que foi interrompido e recoloca na fila. O `esteira.pid` impede duas esteiras ao mesmo tempo.

## Quando o script para

- `situacao: concluida`: sistema concluído. Leia `progresso.md` e `retrospectiva.md`. Especificou funcionalidade nova depois? Rode `./esteira.sh` de novo: ele reabre só para ela (ver "Reabertura" no `SKILL.md`).
- `situacao: erro`: a preparação achou falta da entrevista. Resolva e rode de novo.
- `situacao: orcamento_esgotado`: o orçamento total da política acabou. Aumente na política e rode de novo para continuar.
- Três ciclos seguidos sem fechar fatia: problema de ambiente (permissão, pasta não confiável, banco, crédito). Veja os logs da última fase C.

## Tempo

O tempo de relógio é quase o número de ondas vezes a duração média do goal. Para encurtar, em ordem de efeito:

1. **Mais fatias por onda:** política com "Crítica em paralelo: com não críticas" e fatias com tabelas disjuntas (`paralelismo.md`).
2. **Menos sessões por fatia:** P e M sem squad; multilente só em crítica; consultores só em crítica.
3. **Menos repetição:** modo direto sem worktree e sem instalação; aceite com cache pela árvore; fase C e fase A na mesma sessão.
4. **Testes rápidos:** testes da fatia por arquivo, nunca só pelo nome; nível 2 só no aceite; suíte completa só no `suite.sh`, uma vez por árvore (ver `testes.md` da `spec-loop`).
5. **Menos reprovação:** "Encaixe no código" e "Substitui" preenchidos na spec, e invariante, ponta a ponta, teste pulado e asserção alterada conferidos pelo aceite em segundos, antes de custar uma rodada do verificador.

Antes de mexer na política para ganhar tempo, olhe o `logs/tempos.tsv`: ele diz se o tempo está nas sessões, nos testes ou na suíte.

## Limitações conhecidas

- O custo é lido da linha de resultado do log em stream-json. Se o formato mudar numa versão do Claude Code, ajuste a função `custo_do_log` do script.
- O limite de custo por fatia é conferido depois do goal, não durante. Durante, quem segura são os limites de turnos e de tempo.
- O cache do aceite confia que a mesma árvore dá o mesmo resultado. Mudança fora do git (banco, `.env`, Docker) não invalida o cache; a suíte completa nos gatilhos cobre isso.
