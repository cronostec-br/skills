# Retrospectiva

O encerramento escreve `docs/esteira/retrospectiva.md`. Ela não é para o sistema que foi construído: é para o método. O humano leva esse arquivo para onde mantém as skills, e cada execução real vira evidência para a próxima versão.

Fonte de tudo: `estado/*.json`, `aprendizados/*.md`, `progresso.json` e os logs. Números, não impressões.

## Modelo

```markdown
# Retrospectiva da esteira: <sistema>

## Números

- Fatias: <implementadas> implementadas, <bloqueadas> bloqueadas, <criadas pela esteira> criadas durante a execução
- Ondas: <n>, média de <x> fatias por onda
- Tempo de relógio: <total>; custo: US$ <total>
- Previsto x real: <fatias cujo minutos por ponto ficou acima de 2x a média, com o tamanho previsto>

## Onde foi o tempo

Do `logs/tempos.tsv`, somado por etapa e por fatia.

| Etapa | Total | Média por fatia | Maior (fatia) |
|---|---|---|---|
| Sessões: fase A, goal, fase C, encerramento | | | |
| Aceite: testes da fatia, afetados, lint, typecheck, ponta a ponta | | | |
| Suíte completa (rodadas e do cache) | | | |

Tempo de teste que cresce fatia após fatia aponta teste no nível errado; sessão longa com poucos turnos aponta espera por teste.

## Reprovações

| Passo da verificação | Vezes | Fatias | Motivo mais comum |
|---|---|---|---|
| 2. Exemplos | | | |
| 4. Entrega a mais | | | |

## Aceite determinístico

| Checagem do aceite.sh | Falhas | Fatias |
|---|---|---|

## Advisor

| Gatilho | Consultas | Decisões que ele mudou |
|---|---|---|

## Bloqueios

| Motivo | Fatias | Era evitável na entrevista? |
|---|---|---|

## Paralelismo

- Conflitos de merge: <n>, em <arquivos>
- Fatias que voltaram para rodar sozinhas: <lista e motivo>
- Conflitos entre aprendizados da mesma onda: <n>
- Ondas de uma fatia: <n> de <total>; regra que impediu juntar (crítica sozinha, mesmas tabelas, mesma área, dependência): <contagem por regra>
- Tempo por fase: média de minutos em fase A, goal (implementar, verificar, aceite) e fase C; aceites servidos do cache: <n>

## Sinais para o método

<Três a cinco observações objetivas sobre regras, templates ou etapas que geraram atrito. Cada uma com a evidência acima que a sustenta. Exemplo: "Passo 4 reprovou 6 vezes por estado de tela não pedido: a seção 9 do template não deixa claro que estados fora da lista são entrega a mais.">
```
