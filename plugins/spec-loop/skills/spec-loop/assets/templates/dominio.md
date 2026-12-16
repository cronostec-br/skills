# Modelo de domínio

<!-- Entra sempre no contexto da implementação. Uma linha por definição, zero enfeite.
     Não descreve tela, endpoint nem tecnologia. -->

## Glossário

| Termo | Definição | Não usar |
|---|---|---|
| `<termo>` | <uma linha> | <sinônimos proibidos> |

## Entidades

### `<Entidade>`

- **Representa:** <o que é no mundo real, uma linha>
- **Campos que importam:** `campo` (<significado>), `campo` (<significado>)
- **Relacionamentos:** <pertence a / tem muitos / ...>

## Invariantes

- **INV-LA2612161430-01:** <regra que nunca pode ser violada>
- **INV-LA2612161430-02:** <...>

<!-- ID: INV-<prefixo da funcionalidade que a criou>-NN. Nunca é reaproveitado nem renumerado.
     Invariantes antigas (INV-07) mantêm o ID. Invariante removida fica como
     "INV-<prefixo>-NN: removida em AAAA-MM-DD, ver fatia <id>".
     Termo novo entra na posição alfabética do glossário, não no fim: duas pessoas acrescentando ao mesmo
     tempo raramente escolhem a mesma linha, e o merge não conflita. -->

## Estados e transições

### `<Entidade>`

| De | Para | Quando | Invariante |
|---|---|---|---|
| `rascunho` | `ativo` | <evento> | INV-<prefixo>-NN |

## Termos legados

<!-- Só em projeto adotado com código existente. Mapeia o nome que está no código para o termo do domínio. -->

| No código | Termo do domínio | Situação |
|---|---|---|
| `<nome_antigo>` | `<termo>` | renomear quando a área for tocada |
