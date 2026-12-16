# Workspace <sistema>

<!-- Gerado pela preparação da esteira. Vira o CLAUDE.md da raiz do workspace e de cada pasta de fatia isolada. -->

Repositórios lado a lado (cada pasta é um repositório git independente):

| Pasta | Papel | Pode alterar na fase B |
|---|---|---|
| `<sistema>-specs/` | domínio, escopo, ADRs, specs, política, estado da esteira | só `docs/esteira/estado/<id>.json` e `docs/esteira/aprendizados/<id>.md` |
| `<sistema>-api/` | projeto de código | sim, no branch `esteira/<id>` |
| `<sistema>-frontend/` | projeto de código | sim, no branch `esteira/<id>` |
| `<sistema>-design-system/` | referência | não |

- Domínio, escopo, ADRs, specs e política: `<sistema>-specs/docs/`. Estado da esteira: `<sistema>-specs/docs/esteira/`.
- `.claude/` e `aceite.sh` aqui são links para o repositório de specs.
- Antes de alterar um projeto, leia o `AGENTS.md` dele.
- Git sempre por projeto: `git -C <sistema>-api ...`. Commit `<id>: <nome da fatia>` em cada projeto alterado.
- Portas e prefixos pelo `ESTEIRA_SLOT`, conforme os `AGENTS.md`.
- Nunca: push, `reset --hard`, reescrever histórico, recriar o banco, `docker compose down -v`.
