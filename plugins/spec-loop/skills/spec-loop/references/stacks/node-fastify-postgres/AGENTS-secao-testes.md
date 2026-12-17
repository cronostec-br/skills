## Testes

### Onde cada coisa é testada

- Exemplos numéricos da spec (cálculo, conversão, arredondamento, dinheiro): teste unitário da função de domínio em `src/**`, sem banco e sem HTTP.
- Cenários de estado antes e depois: teste de integração em `tests/integracao/<area>/`, com `criarAppTeste(pluginDaArea)` e `app.inject()`.
- Contrato: a resposta é validada contra o `openapi.json` dentro do próprio teste de integração.
- Todo teste começa o nome com a fatia e o exemplo: `describe('LA2612161430-07 E3 ...')`.
- Teste que tenta violar uma invariante cita o ID dela no nome: `it('LA2612161430-07 INV-LA2612161430-02 recusa saldo negativo')`.
- Nunca `.skip`, `.only` ou `.todo` em teste commitado.

### O que rodar e quando

| Momento | Comando |
|---|---|
| A cada mudança durante a fatia | `npm run test:fatia -- "LA2612161430-07"` (só os arquivos que citam a fatia) e, quando mexer em código usado por outras áreas, `npm run test:afetados` |
| Ao fechar a fatia | Na esteira, nada à mão: o `aceite.sh` roda testes da fatia, afetados desde a base, lint, typecheck e o ponta a ponta. Fora da esteira: `npx vitest run --changed <commit de início da fatia>`, typecheck e lint |
| Na integração (nunca dentro da fatia) | `npm run test:completo`, pelo `suite.sh` da esteira |

Nunca `vitest run -t "<fatia>"` sem arquivos: o filtro por nome carrega todos os arquivos de teste e clona um banco para cada um.

Se a suíte completa falhar, use os commits por fatia para achar a fatia que quebrou e reabra só ela.

### Banco

- O banco de teste sobe uma vez com `npm run test:db:subir` e fica de pé.
- Nunca apagar, recriar ou resetar o banco para rodar testes. O setup clona um banco modelo por arquivo e só refaz o modelo quando migration, seed ou fixture mudam.
- Teste não depende de banco vazio: cria os próprios dados e filtra as asserções por eles.
- Teste de integração nunca importa o app inteiro, só o plugin da área.
