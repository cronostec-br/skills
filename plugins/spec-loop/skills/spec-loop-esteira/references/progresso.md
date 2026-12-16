# Progresso

Visão geral em `docs/esteira/`:

- `progresso.json`: estado geral. Escrito pela preparação, fase A, fase C e encerramento.
- `estado/LA2612161430-07.json`: estado de cada fatia. A fase B escreve o da sua fatia; é assim que fatias paralelas reportam sem disputar arquivo.
- `progresso.md`: a visão para o humano, regenerada a partir dos dois a cada fase. Abra no editor com pré-visualização, ou `watch -n 60 head -40 docs/esteira/progresso.md`.
- `progresso-historico.md`: o texto das ondas antigas, mais nova no topo. Nada se apaga: sai do `progresso.md` e entra aqui.

**Tamanho do `progresso.md`.** Ele guarda o cabeçalho, as tabelas e o texto só das 3 últimas ondas (e de pausa ou reabertura ainda em curso). Ao escrever a seção de uma onda nova, a fase C move as seções além dessas para o topo do `progresso-historico.md`. Motivo: na execução do MagiCRM o arquivo chegou a 285 KB e 95 seções, e a fase C o lia e reescrevia de 5 a 10 vezes por ciclo.

## Percentual

Pontos por tamanho: P = 1, M = 2, G = 3. Percentual por pontos, não por contagem.

Fatias em andamento contam pela etapa (lida do `estado/Fxx.json`):

| Etapa | Fração |
|---|---|
| Fase A concluída (spec refinada, goal escrito) | 0,15 |
| Implementação concluída | 0,60 |
| Verificação aprovada | 0,80 |
| Aceita (fase B concluída) | 0,90 |
| Integrada | 1,00 |

```
implementado = (pontos das implementadas + soma de pontos × fração das em andamento) / pontos totais
bloqueado    = pontos das bloqueadas e das que dependem delas / pontos totais
```

Quebrar ou criar fatias muda o total, e o percentual pode recuar. É informação, não erro.

## Estimativa de término

Com paralelismo, o que importa é tempo de relógio, não a soma das durações. Só aparece depois de duas ondas.

```
minutos por ponto = duração de relógio das ondas concluídas / pontos integrados nelas
restante          = pontos que faltam (sem bloqueadas) × minutos por ponto
faixa             = restante com o menor e o maior minutos por ponto entre as ondas
```

## Custo

O script soma em `estado/LA2612161430-07.json` o custo de cada goal, lido da linha de resultado do log em stream-json. A fase C soma tudo em `custo_total_usd`. Custo das fases A e C entra como custo da onda.

```
custo por ponto   = custo das fatias implementadas / pontos delas
custo restante    = pontos que faltam × custo por ponto
```

Mostrar ao lado do orçamento da política, quando houver.

## Formato do `progresso.md`

```markdown
# Esteira: <nome do sistema>

<!-- alertas: afastamento do modelo, orçamento acima de 80% -->

**Implementado:** [██████████░░░░░░░░░░] 48%   **Bloqueado:** 6%
**Onda atual (3):** LA2612161430-09 verificando · LA2612161430-11 implementando · LA2612161430-12 aceita
**Término estimado:** 3h40 (entre 2h50 e 5h10), por volta de 21:30
**Custo:** US$ 18,40 de US$ 60,00 · estimado ao fim: US$ 39,00
**Advisor:** ativo   **Decisões estruturais:** 3 de 8

## Fatias

| Id | Fatia | Tam | Onda | Status | Duração | Custo | Testes | Reprov. |
|---|---|---|---|---|---|---|---|---|
| LA2612161430-01 | ... | M | 1 | implementada | 42 min | US$ 2,10 | 35 s | 0 |

## Decisões para revisar

- **LA2612161430-05, ADR-LA2612161430-02:** <decisão> (descartado: <alternativa>; advisor: sim)

## Bloqueios

- **LA2612161430-10:** <motivo>. Destrava com: <o que precisa>. Afeta: LA2612161430-12, LA2612161430-13.

## Aprendizados

- LA2612161430-03: <uma linha>

## Tempo de teste por fatia

<se crescer fatia após fatia, algum teste está no nível errado>
```

Modelos dos JSON em `assets/`.
