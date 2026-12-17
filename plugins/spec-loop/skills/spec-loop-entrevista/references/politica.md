# Política de autonomia da esteira

A esteira nunca para para perguntar. Quando um aprendizado exige decisão, ela consulta o advisor e decide dentro desta política. Cada pergunta abaixo vira uma linha da política. Faça todas: a que ficar sem resposta vira decisão sem critério.

## Perguntas

1. **Ambiguidade:** quando a spec permitir duas leituras, prefere a mais simples ou a mais flexível?
2. **Termos:** a esteira pode criar termo novo no domínio livremente, só como subdivisão de um existente, ou nunca?
3. **Invariantes:** pode adicionar? Pode alterar? Pode remover?
4. **Fatias:** pode quebrar uma fatia em duas? Pode criar fatia nova fora do plano? Pode reordenar?
5. **Dependências de código:** pode adicionar biblioteca fora da stack? Com que critério (licença, manutenção, tamanho)?
6. **Dado faltando:** se a fixture real não cobre um caso, gera dado sintético ou bloqueia a fatia?
7. **Terceiro indisponível:** implementa com dublê (mock) e segue, ou bloqueia?
8. **Não escopo:** confirmar que item do não escopo nunca entra (a resposta esperada é "nunca": a fatia é implementada sem essa parte).
9. **Limite de mudança:** depois de quantas decisões estruturais a esteira sinaliza no topo do progresso que o modelo se afastou do entrevistado? (Ela continua implementando.)
10. **Tentativas:** quantas reprovações seguidas na verificação antes de escalar (replanejar com o advisor)? A esteira nunca bloqueia por isso. (Padrão: 3.)
11. **Suíte completa:** a cada quantas fatias? (Padrão: 3.)
12. **Paralelismo:** quantas fatias independentes podem rodar ao mesmo tempo? (Padrão: 3. Use 1 para desligar.) E fatia crítica: sozinha, com não críticas, ou livre? (Padrão: sozinha.)
13. **Tempo e turnos por fatia:** limites para P, M e G. (Padrão: 40, 90 e 150 minutos; 30, 50 e 80 turnos.)
14. **Orçamento:** teto de custo por fatia (P, M, G) e para a execução inteira, ou "sem teto". Fatia que estoura sobe a escada de escalonamento; execução que estoura para, e continua quando o teto for aumentado.
15. **Modelos:** qual modelo implementa e verifica, e qual é o advisor? (Padrão: o mais forte disponível nos dois papéis quando qualidade pesa mais que custo; Sonnet com advisor Opus quando o custo pesa.)

## Template de `docs/politica-esteira.md`

```markdown
# Política da esteira

<!-- Escrita na entrevista. A esteira consulta antes de qualquer decisão. Não editar durante a execução. -->

| Situação | Regra |
|---|---|
| Spec ambígua | <mais simples | mais flexível> |
| Termo novo | <livre | só subdivisão | proibido> |
| Invariante | adicionar: <sim/não>; alterar: <sim/não>; remover: <sim/não> |
| Fatia | quebrar: <sim/não>; criar nova: <sim/não>; reordenar: <sim/não> |
| Biblioteca nova | <proibido | permitido se: ...> |
| Dado faltando na fixture | <sintético | bloqueia> |
| Terceiro indisponível | <dublê e segue | bloqueia> |
| Item do não escopo | nunca entra; a fatia segue sem ele |
| Alerta de afastamento | após <N> decisões estruturais |
| Reprovações antes de escalar | <3> |
| Suíte completa | a cada <3> fatias |
| Fatias em paralelo | até <3> |
| Crítica em paralelo | <não | com não críticas | sim> |
| Modelo | principal <opus | sonnet>; advisor <opus> |
| Limite por fatia (minutos) | P <40>, M <90>, G <150> |
| Limite por fatia (turnos) | P <30>, M <50>, G <80> |
| Orçamento por fatia (US$) | P <2>, M <5>, G <10> ou sem teto |
| Orçamento total (US$) | <60> ou sem teto |

## Observações do usuário

<qualquer orientação que não coube na tabela>
```
