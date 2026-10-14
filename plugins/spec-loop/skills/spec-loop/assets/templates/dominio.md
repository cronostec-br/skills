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

- **INV-01:** <regra que nunca pode ser violada>
- **INV-02:** <...>

<!-- Numeração nunca é reaproveitada. Invariante removida fica como "INV-NN: removida em AAAA-MM-DD, ver fatia NN". -->

## Estados e transições

### `<Entidade>`

| De | Para | Quando | Invariante |
|---|---|---|---|
| `rascunho` | `ativo` | <evento> | INV-NN |

## Termos legados

<!-- Só em projeto adotado com código existente. Mapeia o nome que está no código para o termo do domínio. -->

| No código | Termo do domínio | Situação |
|---|---|---|
| `<nome_antigo>` | `<termo>` | renomear quando a área for tocada |
