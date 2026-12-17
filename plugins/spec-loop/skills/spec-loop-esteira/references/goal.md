# Goal da fatia

O `/goal` do Claude Code roda turnos até um avaliador confirmar a condição. O avaliador é um modelo pequeno que **só lê a conversa**: não roda comando nem abre arquivo. Por isso a condição se apoia em duas provas que aparecem na conversa e são difíceis de fingir:

- a saída do `aceite.sh`, um script que confere mecanicamente exemplos testados, testes passando, lint, typecheck, testes de outras fatias intactos, commit, aprendizado e verificação registrados;
- o relatório do verificador, que julga o que script nenhum julga.

A condição tem até 4.000 caracteres. Cabem os critérios de aceite da seção 10, que é o que precisa estar lá.

O avaliador pode concluir que a condição é impossível. A fatia não para por isso: a sessão registra o que falta, e a escada de escalonamento (`autonomia.md`) continua na próxima tentativa. O único fim legítimo sem aceite é o bloqueio por fato externo.

## Modelo

```
Use a skill spec-loop-esteira, fase B, para implementar a fatia <LA2612161430-07> (<nome>), tamanho <P|M|G>, spec em <<sistema>-specs/docs/specs/area/LA2612161430-07-nome.md>, projetos afetados <api, frontend>. O estado da esteira fica em $ESTEIRA_RAIZ/docs/esteira/. Você está em <pasta> (modo <direto|isolado>): cada projeto é um repositório no branch esteira/<LA2612161430-07>; commit_inicio por projeto em estado/<LA2612161430-07>.json.

A fatia só está concluída quando a conversa mostrar, depois da última alteração de código:

1. A saída de `./aceite.sh <LA2612161430-07> --fase b` terminando com a linha "ACEITE OK <LA2612161430-07>".
2. O relatório do verificador da <LA2612161430-07> com "Resultado: APROVADA".
3. Cada critério de aceite abaixo marcado com a evidência (teste, arquivo ou saída de comando):
   - <critério 1>
   - <critério 2>
   - <...>
4. A saída de `jq -r .status "$ESTEIRA_RAIZ/docs/esteira/estado/<LA2612161430-07>.json"` igual a "aceita".

Não está concluída se: algo da seção 11 (fora de escopo) foi implementado; algo no repositório de specs ou numa referência foi alterado (dominio.md, ADRs, escopo.md, docs/escopo/, outras specs, design system); o banco de teste foi recriado; alguma decisão estrutural contrariou docs/politica-esteira.md.

Também é fim legítimo, e só ele: a fatia registrada como "bloqueada" em estado/<LA2612161430-07>.json por fato externo (credencial ou resposta real de terceiro sem dublê possível), com motivo e o fato que destrava, depois de consulta ao advisor. Reprovação, limite ou ambiguidade nunca bloqueiam: seguir a escada de references/autonomia.md da skill. Nenhuma decisão é devolvida ao humano.

Execução não interativa: subagentes e comandos sempre em primeiro plano; nunca termine um turno esperando tarefa em segundo plano.

Testes durante a implementação: só os arquivos da fatia (test:fatia do AGENTS.md) e os afetados; o resto é do aceite.

Fechamento pela fase B da skill: commit, `./aceite.sh <LA2612161430-07> --fase b --sem-verificacao` junto com o verificador; aprovada, gravar verificacao e verificacao_aprovada_commit; aceite completo do cache.

Limite: <limite_turnos> turnos. Ao chegar perto, commite o que tem como "<LA2612161430-07>: WIP" e registre em estado/<LA2612161430-07>.json o plano do que falta; a próxima tentativa continua desse branch.
```

## Por que cada parte está lá

- **Item 1** é o freio que não negocia. Se o script não diz OK, não acabou, por mais convincente que seja a explicação do agente.
- **Item 2** garante a sessão limpa: quem aprova o comportamento é o verificador, não quem implementou.
- **Item 3** é o aceite da fatia nas palavras da spec.
- **Item 4** é o que a fase C lê para saber que pode integrar.
- **As restrições** barram entregar demais e mexer em documento compartilhado, que quebraria as fatias paralelas.
- **Os testes durante a implementação** ficam no nível 1, por arquivo. Antes, o agente rodava à mão o que o aceite rodaria de novo, e filtrava só pelo nome, o que carregava o projeto inteiro.
- **O fechamento** põe freios e verificação em paralelo: o verificador julga, o `aceite.sh` testa, e nenhum dos dois espera o outro. Antes, cada lente rodava os mesmos testes, ao mesmo tempo e no mesmo banco, e o aceite rodava tudo de novo depois.
- **O limite de turnos** impede uma fatia de consumir a esteira. O limite de tempo, aplicado pelo script, cobre o caso de turnos longos.
