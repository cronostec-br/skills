# Convenções deste projeto

<!-- Lido pelo agente antes de escrever qualquer código. Curto: entra em todo contexto. -->

## Comandos

- Instalar: `<comando>`
- Lint: `<comando com cache>`
- Typecheck: `<comando incremental>`
- Subir banco de teste: `<comando>` (sobe uma vez e fica de pé)

## Testes: o que rodar e quando

| Momento | Comando |
|---|---|
| A cada mudança durante a fatia | `<testes afetados>` e `<testes da fatia> "LA2612161430-07"` |
| Ao fechar a fatia | `<testes afetados desde o commit de início da fatia>`, lint e typecheck |
| A cada 3 fatias, no fim, ou se a fatia mexeu em migration, seed, fixture ou código compartilhado | `<suíte completa>` |

## Onde cada coisa é testada

- Exemplo numérico da spec: unitário da função de domínio, sem banco e sem HTTP.
- Estado antes e depois: integração com banco, subindo só a parte do app daquela área.
- Ponta a ponta: só o caminho principal da fatia.
- Todo teste começa o nome com fatia e exemplo: `LA2612161430-07 E3 ...`.

## Banco

- Nunca apagar, recriar ou resetar o banco para rodar testes. O setup de testes cuida disso.
- Teste não depende de banco vazio: cria os próprios dados e filtra as asserções por eles.

## Execução paralela

- Portas e prefixos de recurso vêm de `ESTEIRA_SLOT` (vazio = 0): servidor em `<porta base> + slot`, ponta a ponta em `<porta base> + 100 + slot`.
- Estado da esteira fica em `$ESTEIRA_RAIZ/docs/esteira/`, nunca no worktree.

## Onde estão as coisas

- Domínio: `docs/dominio.md` (fonte única de vocabulário)
- Specs: `docs/specs/<area>/`
- Decisões: `docs/decisoes/`
- Política da esteira: `docs/politica-esteira.md`
- Fixtures de dado real: `<caminho>`

## Stack

<linguagem, framework, banco, versão. Uma linha cada.>

## Regras

1. Nomes de tabela, coluna, classe, função e rota usam os termos do `dominio.md`. Termo que não existe lá não entra no código.
2. Implementar só o que a spec da fatia pede. O que está em "Fora de escopo" não se faz, mesmo que pareça óbvio.
3. Dependência nova ou mudança de arquitetura exige ADR antes.
4. Comentário explica o porquê e a armadilha, não o quê.
5. <convenções de estilo específicas do projeto>

## Pronto significa

Lint, typecheck e testes do nível 2 passando, e todos os itens do critério de aceite da spec marcados.
