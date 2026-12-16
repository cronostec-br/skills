# <Nome da funcionalidade>

- **Prefixo:** LA2612161430
- **Aberta por:** <nome> em AAAA-MM-DD HH:MM
- **Áreas:** <áreas de domínio que ela toca>

<!-- Arquivo: docs/escopo/<prefixo>-<nome>.md. Nunca entra no contexto da implementação.
     Só quem trabalha nesta funcionalidade edita este arquivo.
     Fatias, ADRs e invariantes criadas por ela usam o prefixo acima: LA2612161430-01, ADR-LA2612161430-01,
     INV-LA2612161430-01. A sequência é local ao prefixo e nunca é reaproveitada. -->

## Recorte

- <o que esta funcionalidade entrega>

## Não escopo

- **<item>:** <por que ficou de fora, de propósito>

## Premissas em aberto

| Premissa | Dono | O que destrava | Parada desde |
|---|---|---|---|
| <o que falta saber ou receber> | <pessoa ou empresa> | LA2612161430-03 | AAAA-MM-DD |

## Ordem das fatias

<!-- A ordem é a das linhas. Reordenar muda a linha, nunca o ID.
     "Depende de" pode citar fatia de outra funcionalidade (ID completo). -->

| Id | Fatia | Status | Tamanho | Depende de | Por que nesta posição |
|---|---|---|---|---|---|
| LA2612161430-01 | <nome> | pronta | M | nenhuma | <maior incerteza do modelo> |
| LA2612161430-02 | <nome> | rascunho | P | LA2612161430-01 | <...> |

## Pronto para a esteira

<!-- Os itens do ambiente (política, squad, AGENTS.md, fixture) ficam no docs/escopo.md. -->

- [ ] Nenhum termo em aberto no `dominio.md` para esta funcionalidade
- [ ] Toda fatia da tabela acima tem spec, ao menos em rascunho, com tamanho e dependências
- [ ] Premissas em aberto não bloqueiam a primeira fatia
