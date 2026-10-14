# Referência de stack: Node + Fastify + Postgres + Vitest

Ordem de aplicação:

1. `docker-compose.test.yml` na raiz e `npm run test:db:subir`.
2. `tests/setup/` e `tests/helpers/` no projeto. Ajustar em `urls.ts` os papéis e em `global.ts` os caminhos das migrations, seeders, fixture e os nomes dos scripts.
3. `vitest.workspace.ts` na raiz (substitui a config de projetos atual, se houver).
4. Mesclar os scripts de `scripts-package.json` no `package.json`. Adicionar `.cache/` ao `.gitignore`.
5. Mesclar `claude-settings.json` em `.claude/settings.json` (bloqueia comandos que apagam o banco).
6. Colar `AGENTS-secao-testes.md` no `AGENTS.md`.
7. Migrar os testes de integração existentes para `criarAppTeste(plugin)` aos poucos, começando pelos mais lentos.

Antes de aplicar, vale medir: `npx vitest run --reporter=verbose` mostra o tempo por arquivo e aponta onde está o grosso do tempo.

## Frontend (React + Vite com client gerado do OpenAPI)

- Depois de qualquer mudança de schema na API: regenerar o contrato no frontend e rodar o typecheck dele. É a verificação de contrato mais barata que existe.
- Lint e typecheck com cache, iguais aos do backend.
- Ponta a ponta (Playwright, por exemplo) só para o caminho principal de cada fatia, e só nos níveis 2 e 3.

## Execução paralela (esteira)

O setup já suporta várias execuções ao mesmo tempo contra o mesmo Postgres: modelo nomeado pelo hash, construção protegida por trava e com nome provisório, clones com prefixo da execução e limpeza só dos próprios clones. Modelos antigos (`modelo_<hash>`) se acumulam conforme as migrations mudam; apague os que não são mais usados de vez em quando.
