## Testes

### Onde cada coisa é testada

- Exemplos numéricos da spec (cálculo, conversão, arredondamento, dinheiro): teste unitário da função de domínio em `src/**`, sem banco e sem HTTP.
- Cenários de estado antes e depois: teste de integração em `tests/integracao/<area>/`, com `criarAppTeste(pluginDaArea)` e `app.inject()`.
- Contrato: a resposta é validada contra o `openapi.json` dentro do próprio teste de integração.
- Todo teste começa o nome com a fatia e o exemplo: `describe('LA2612161430-07 E3 ...')`.

### O que rodar e quando

| Momento | Comando |
|---|---|
| A cada mudança durante a fatia | `npm run test:afetados` e `npm run test:fatia -- "LA2612161430-07"` |
| Ao fechar a fatia | `npx vitest run --changed <commit de início da fatia>`, mais typecheck e lint |
| A cada 3 fatias, no fim da esteira, ou se a fatia mexeu em migration, seed, fixture, model ou plugin compartilhado | `npm run test:completo` |

Se a suíte completa falhar, use os commits por fatia para achar a fatia que quebrou e reabra só ela.

### Banco

- O banco de teste sobe uma vez com `npm run test:db:subir` e fica de pé.
- Nunca apagar, recriar ou resetar o banco para rodar testes. O setup clona um banco modelo por arquivo e só refaz o modelo quando migration, seed ou fixture mudam.
- Teste não depende de banco vazio: cria os próprios dados e filtra as asserções por eles.
- Teste de integração nunca importa o app inteiro, só o plugin da área.
