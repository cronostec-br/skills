# Testes que não ficam mais lentos a cada fatia

O tempo de teste tem que ficar estável conforme o sistema cresce. Duas coisas o fazem crescer: rodar tudo sempre e recriar o banco a cada execução. A primeira faz o tempo subir a cada fatia; a segunda multiplica esse tempo.

## Os três níveis

| Nível | Quando | O que roda |
|---|---|---|
| 1 | A cada mudança, durante a fatia | Os arquivos de teste que citam a fatia (`LA2612161430-07`) e, ao mexer em código compartilhado, os relacionados pelo grafo de imports |
| 2 | Ao fechar a fatia, só no `aceite.sh`, em paralelo com o verificador | Testes da fatia, afetados pelo diff da fatia inteira, o ponta a ponta da fatia, mais lint e typecheck |
| 3 | A cada 3 fatias, no fim, ou por gatilho, sempre na integração (fase C da esteira, pelo `suite.sh`), nunca dentro da fatia | Suíte completa, em paralelo, uma vez por versão do código |

**Testes da fatia por arquivo, não por nome.** Filtrar pelo nome (`vitest -t`, `jest -t`) carrega e prepara todos os arquivos de teste do projeto antes de filtrar: com banco por arquivo, um clone para cada um. O custo cresce com o sistema, não com a fatia. Ache os arquivos que citam o ID e passe só eles ao runner.

**O nível 2 não se roda à mão.** Na esteira, quem implementa roda o nível 1; o nível 2 é do `aceite.sh`, e com o cache por árvore ele não roda duas vezes sobre o mesmo código.

Gatilho do nível 3: a fatia mexeu em migration, seed, fixture, model ou código compartilhado (autenticação, tratamento de erro, configuração). O grafo de imports não enxerga dependência via banco, então nesses casos "afetados" mente.

Se o nível 3 falhar, os commits por fatia dizem qual fatia quebrou. A correção entra como fatia nova com o teste que falhou no critério de aceite. Não se reescreve histórico.

## Banco

- **Migra uma vez, testa muitas.** Um banco modelo com migrations, seeds e a fixture de dado real. Ele só é refeito quando um desses arquivos muda (compare um hash deles).
- **Clone por arquivo de teste.** Cada arquivo recebe uma cópia do modelo. Clonar custa milissegundos; migrar custa segundos.
- **Banco de teste rápido.** Em memória e sem fsync. Durabilidade não importa ali.
- **Nunca recriar para testar.** Escrito no `AGENTS.md` e, onde a ferramenta permitir, bloqueado nas permissões do agente.
- **Teste independente de banco vazio.** Cria os próprios dados e filtra as asserções por eles.
- **Pronto para execução paralela.** Várias fatias podem rodar testes ao mesmo tempo, em worktrees diferentes, contra o mesmo servidor de banco. Para isso: o banco modelo leva o hash no nome (worktrees com migrations diferentes usam modelos diferentes), a criação do modelo é protegida por trava, os clones levam um prefixo único da execução e a limpeza remove só os clones da própria execução. Portas e nomes de recursos vêm de `ESTEIRA_SLOT`.

Por que clone e não rollback por teste: rollback exige que toda a aplicação use a mesma conexão dentro de uma transação externa. Com ORM e SQL direto convivendo, ou com código que abre as próprias transações, isso fica frágil. O clone isola sem tocar no código da aplicação.

## Formato dos testes

- Exemplo numérico: unitário da função de domínio. Milissegundos.
- Estado antes e depois: integração com banco.
- Ponta a ponta: só o caminho principal da fatia.
- Teste que tenta violar uma invariante leva o ID dela no nome (`LA2612161430-07 INV-LA2612161430-02 ...`). É o que permite conferir mecanicamente que toda invariante citada na spec tem teste.
- Nenhum `.skip`, `.only` ou `.todo` commitado: um exemplo pulado passa no runner e some da verificação.
- Teste de outra fatia não muda de asserção. Quando a fatia muda um comportamento existente, a spec declara em "Substitui" quais exemplos ela troca.
- Teste de integração sobe só a parte do app daquela área. Se importar o app inteiro, a ferramenta conclui que todo teste depende de tudo e o nível 1 vira suíte completa.
- Contrato entre backend e frontend: quando o client do frontend é gerado do contrato da API, regenerar e rodar o typecheck do frontend pega quebra de contrato sem subir navegador.

## Medir

Registre o tempo de teste de cada fatia (na esteira, `docs/esteira/logs/tempos.tsv`). Se crescer fatia após fatia, algum teste está no nível errado: um exemplo numérico virou integração, ou um teste importa o app inteiro.

## Stacks

A implementação concreta destas regras fica em `stacks/<stack>/`. Leia só a da stack do projeto.

- `stacks/node-fastify-postgres/`: Node, Fastify, Postgres, Vitest, React com client gerado do OpenAPI.
