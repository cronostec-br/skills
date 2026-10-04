# Advisor

O advisor do Claude Code é um modelo mais forte que o principal, consultado em momentos de decisão. Ele lê a conversa inteira de quem consulta. Subagentes herdam o advisor configurado.

## Gatilhos obrigatórios

O Claude Code deixa o momento da consulta a critério do modelo. Na esteira, consulte sempre que:

1. A spec permitir duas leituras ou contradisser o domínio.
2. Surgir aprendizado estrutural (ver `aprendizado.md`).
3. A verificação reprovar pela segunda vez.
4. Antes de bloquear uma fatia.
5. Antes de propagar mudança que altera mais de duas specs seguintes.
6. Antes de declarar uma lacuna de contrato como dúvida estrutural.

Fora desses casos, não consulte. Cada chamada custa tokens no preço do modelo advisor.

## Ritual de consulta

O advisor só sabe o que está na conversa. Subagente começa com contexto limpo e não tem o escopo nem o histórico. Antes de pedir conselho, leia para dentro da conversa:

1. `docs/escopo.md` (só aqui ele entra no contexto da implementação).
2. `docs/politica-esteira.md`.
3. As seções de fatias e decisões do `docs/esteira/progresso.md`.
4. As ADRs relevantes à dúvida.

Depois escreva a dúvida em até cinco linhas: o que tentou, o que encontrou, as opções que vê e o que a política diz sobre elas. Então peça a consulta.

## Depois da consulta

- A sugestão respeita a política: aplique.
- A sugestão contraria a política: a política vence. Se nenhuma opção permitida resolve, bloqueie a fatia e registre a sugestão do advisor no motivo do bloqueio.
- Registre um resumo do conselho, em até três linhas, na ADR da decisão ou no motivo do bloqueio, e marque `advisor: sim` no `progresso.json`.
