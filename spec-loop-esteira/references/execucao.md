# Execução

## Instalar

- As três skills (`spec-loop`, `spec-loop-entrevista`, `spec-loop-esteira`) em `.claude/skills/` do repositório, uma pasta por skill.
- `esteira.sh` na raiz (copiar de `assets/`, com permissão de execução). O `aceite.sh` é copiado pela preparação.
- `.claude/settings.json` com as regras de `assets/claude-settings.exemplo.json`, ajustadas à stack. As regras de `deny` valem mesmo em modo auto.
- `.claude/agents/` com o squad gerado na entrevista.
- `docs/esteira/` é criada pela preparação.

## Requisitos

- Claude Code com `/goal` (v2.1.139 ou posterior) e advisor no modo não interativo.
- Hooks habilitados: o `/goal` é um hook de parada e fica indisponível com `disableAllHooks` ou em pasta não confiável. Os worktrees ficam fora da pasta do repositório, então confie também na pasta-mãe deles.
- Advisor exige a API da Anthropic. Variáveis que desligam a busca de feature flags (como `DISABLE_TELEMETRY`) desligam o advisor em silêncio; o script avisa.
- `jq`, `git` com suporte a worktree e `timeout` (no macOS, `gtimeout`, do pacote coreutils). Sem ele, o limite de tempo por fatia não é aplicado.
- Banco de teste de pé, aceitando conexões suficientes para as fatias paralelas.
- O `AGENTS.md` diz como `ESTEIRA_SLOT` vira porta e prefixo de recurso. Sem isso, fatias paralelas disputam porta.

## Rodar

```bash
./esteira.sh
```

| Variável | Padrão | Para quê |
|---|---|---|
| `ESTEIRA_MODELO` | `sonnet` | Modelo principal, do orquestrador e do squad |
| `ESTEIRA_ADVISOR` | `opus` | Advisor; no mesmo nível ou acima do principal |
| `ESTEIRA_PERMISSAO` | `auto` | O `/goal` só roda sem ninguém olhando em modo auto; alternativa: `acceptEdits` com todos os comandos liberados no `settings.json` |
| `ESTEIRA_MAX_CICLOS` | `100` | Teto de segurança do laço |

Paralelismo, limites de tempo e turnos por tamanho e orçamento vêm da `docs/politica-esteira.md`, não de variável. A preparação copia os números para `progresso.json`.

Rode numa branch própria. A esteira faz commits e merges locais e nunca faz push.

## Acompanhar

- `docs/esteira/progresso.md`: percentual, onda atual, estimativa, custo.
- `docs/esteira/logs/`: um log por invocação (`goal-F07.log`, `ciclo3-fase-c.log`...), em JSON por linha.
- O terminal imprime a onda de cada ciclo e uma linha de resumo ao fim.

## Interromper e retomar

Ctrl+C a qualquer momento. Rodar `./esteira.sh` de novo retoma: a fase A acha as fatias interrompidas, remove os worktrees delas e as recoloca na fila.

## Quando o script para

- `situacao: concluida`: sistema concluído. Leia `progresso.md` e `retrospectiva.md`.
- `situacao: erro`: a preparação achou falta da entrevista. Resolva e rode de novo.
- `situacao: orcamento_esgotado`: o orçamento total da política acabou. Aumente na política e rode de novo para continuar.
- Três ciclos seguidos sem fechar fatia: problema de ambiente (permissão, banco, crédito). Veja os logs da última fase C.

## Limitações conhecidas

- O custo é lido da linha de resultado do log em stream-json. Se o formato mudar numa versão do Claude Code, ajuste a função `custo_do_log` do script.
- O limite de custo por fatia é conferido depois do goal, não durante. Durante, quem segura são os limites de turnos e de tempo.
