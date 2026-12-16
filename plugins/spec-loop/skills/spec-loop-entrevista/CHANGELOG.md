# Changelog da skill spec-loop-entrevista

## 2026-10-04

- Primeira versão.

## 2026-10-04 (2)

- Política ganhou paralelismo, limites de tempo e turnos por tamanho e orçamento por fatia e total.
- Squad: fatia P não passa pelo squad; consultores só a partir de M.
- Fatiamento: campo área e regras que favorecem paralelismo.

## 2026-10-15

- Squad: o `verificador` não roda a suíte (freios no `aceite.sh --sem-verificacao`, em paralelo) e aceita base de reverificação.

## 2026-12-16

- Prefixo da funcionalidade gerado no início (iniciais confirmadas + `date +%y%m%d%H%M`, conferido em `docs/` e no remoto) e usado em fatias, ADRs, invariantes, specs e no arquivo de escopo da funcionalidade. Nunca numerar pela última fatia do repositório.
- Modo funcionalidade nova num sistema já especificado: com `dominio.md` existente, lê o que há, entrevista só o que a funcionalidade traz, não refaz política, squad nem `AGENTS.md`.
- Seção "Trabalho em equipe": cada funcionalidade nos próprios arquivos, `dominio.md` como único arquivo dividido, dependência só de fatia que já está no remoto.
