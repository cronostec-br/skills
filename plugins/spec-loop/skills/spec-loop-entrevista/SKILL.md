---
name: "spec-loop-entrevista"
description: "Entrevista estruturada que transforma a explicação de um sistema em tudo que a esteira precisa para implementá-lo sozinha: domínio, escopo, decisões de arquitetura, política de autonomia, squad de agentes e specs de todas as fatias (backend e frontend). Use sempre que o usuário explicar o escopo de um sistema ou produto novo e quiser especificá-lo, pedir para ser entrevistado ou sabatinado sobre um projeto, quiser alinhar entendimento antes de implementar, falar em grill, grill-me, levantamento de requisitos, especificar um sistema inteiro ou preparar um projeto para a esteira, mesmo sem citar o nome da skill."
---

# Entrevista de especificação

Primeira etapa do método spec-loop e a única em que o humano trabalha. Termina com o projeto pronto para a skill `spec-loop-esteira` implementar sem ninguém olhando. Formatos e regras dos documentos vêm da skill `spec-loop`: leia o `SKILL.md` dela antes de começar e use os templates dela.

Por isso a entrevista precisa ser mais completa que uma conversa de alinhamento comum. Toda decisão que ficar para depois vai ser tomada pela esteira, sozinha, com base na política que sair daqui.

## Princípios

- **Decisão é do humano, fato é seu.** Nunca pergunte o que dá para descobrir lendo o repositório, os documentos ou os dados que o usuário anexou. Se precisar de um fato, vá buscar, e só segure as perguntas que dependem dele.
- **Toda pergunta vem com a sua recomendação.** O usuário confirma ou corrige, o que é muito mais rápido que responder do zero.
- **Escreva enquanto entrevista.** Termo que fechou vai para o `dominio.md` na hora. Decisão técnica que fechou vira ADR na hora. Não acumule para o fim.
- **Vocabulário é sagrado.** Se o usuário usa duas palavras para a mesma coisa, ou uma palavra para duas coisas, pare e resolva antes de seguir. Proponha o termo canônico e registre os sinônimos proibidos.
- **Force a precisão com cenários.** Quando uma regra estiver vaga, invente um caso concreto que a teste nas bordas ("e se o colaborador for aprovado depois que o crédito acabou?").

## Como conduzir

### 1. Ouvir e ler

Peça ao usuário para explicar o sistema livremente, se ele ainda não explicou. Leia tudo que existir: repositório, documentos anexados, planilhas, exports de sistema antigo. Se o projeto já tem código, siga também `references/adocao.md` da skill `spec-loop`.

### 2. Montar a árvore de decisões

Cada decisão abre outras que dependem dela. A árvore começa com ramos fixos, para que nada importante fique de fora. Os ramos e as perguntas típicas de cada um estão em `references/arvore.md`. Leia antes da primeira rodada.

### 3. Perguntar em rodadas

A **fronteira** é o conjunto de perguntas que já podem ser respondidas sem chutar a resposta de outra pergunta ainda aberta. Cada rodada leva a fronteira, numerada, no formato:

```
**P1. <título curto>**
<pergunta, com as opções quando houver>

Recomendo: <sua resposta e o motivo em uma linha>

---

**P2. ...**
```

Até 7 perguntas por rodada. Se a fronteira for maior, mande as que destravam mais perguntas seguintes. Pergunta que depende de outra da mesma rodada fica para a próxima.

Depois de cada rodada: registre o que fechou (domínio, ADR), recalcule a fronteira e mande a próxima.

### 4. Fechar

A entrevista termina quando a fronteira está vazia: todos os ramos visitados, nada assumido em silêncio. Mostre um resumo curto do entendimento (o que o sistema faz, o que fica de fora, as decisões principais) e peça confirmação explícita. Sem confirmação, não gere nada da etapa 5.

### 5. Gerar os artefatos

Com a confirmação, gere, nesta ordem:

1. `docs/dominio.md` completo (já vinha sendo escrito).
2. `docs/decisoes/` com as ADRs que faltarem.
3. `docs/escopo.md`, com a tabela de ordem das fatias e o checklist "pronto para a esteira".
4. `docs/politica-esteira.md`, a partir do ramo de autonomia. Template em `references/politica.md`.
5. O squad em `.claude/agents/`. Como compor em `references/squad.md`, templates em `assets/squad/`.
6. As specs de todas as fatias em `docs/specs/<area>/`, em rascunho, com o template da `spec-loop`. Regras de fatiamento em `references/fatiamento.md`.
7. `AGENTS.md`, se ainda não existir, com os comandos de teste da stack escolhida (ver `references/testes.md` e `references/stacks/` da `spec-loop`).

Por fim, percorra o checklist "pronto para a esteira" e mostre ao usuário o que ficou marcado e o que falta. O que faltar é trabalho dele ou pergunta sua, não da esteira.

## Onde roda

Funciona no claude.ai e no Claude Code. No claude.ai, entregue os arquivos para o usuário levar ao repositório. No Claude Code, escreva direto no repositório.

## Não fazer

- Perguntar o que dá para ler.
- Pergunta sem recomendação.
- Seguir com termo ambíguo "para resolver depois".
- Gerar specs antes da confirmação do entendimento.
- Deixar decisão estrutural sem política: se a esteira vai precisar decidir aquilo, a política tem que dizer como.
- Fatia horizontal.
