# Escopo da versão <N>

<!-- Nunca entra no contexto da implementação. Prosa à vontade.
     Não descreve tela, tabela nem tecnologia. -->

## Recorte da versão

- <o que esta versão entrega>

## Não escopo

- **<item>:** <por que ficou de fora, de propósito>

## Premissas em aberto

| Premissa | Dono | O que destrava | Parada desde |
|---|---|---|---|
| <o que falta saber ou receber> | <pessoa ou empresa> | F07 | AAAA-MM-DD |

## Ordem das fatias

| Id | Fatia | Status | Tamanho | Depende de | Por que nesta posição |
|---|---|---|---|---|---|
| F01 | <nome> | pronta | M | nenhuma | <maior incerteza do modelo> |
| F02 | <nome> | rascunho | P | F01 | <...> |

## Pronto para a esteira

<!-- A esteira só começa com todos marcados. -->

- [ ] Nenhum termo em aberto no `dominio.md`
- [ ] Toda fatia da tabela acima tem spec, ao menos em rascunho, com tamanho e dependências
- [ ] `docs/politica-esteira.md` preenchida
- [ ] Squad gerado em `.claude/agents/`
- [ ] `AGENTS.md` com os comandos de teste funcionando
- [ ] Fixture de dado real no lugar
- [ ] Premissas em aberto não bloqueiam a F01
