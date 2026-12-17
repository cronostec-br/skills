# LA2612161430-07. <Nome da fatia>

- **Status:** rascunho | pronta | em andamento | implementada | bloqueada
- **Tamanho:** P | M | G
- **Depende de:** LA2612161430-03, LA2612161430-05 (ou "nenhuma")
- **Crítica:** sim | não
- **Consultores:** <especialistas do squad que opinam nesta fatia, ou "nenhum">
- **Projetos afetados:** <api>, <web>
- **Área:** <área de domínio>
- **ADR relevante:** ADR-<prefixo>-NN-titulo (ou "nenhuma")
- **Substitui:** <exemplos de outras fatias cujo comportamento esta muda, "F03 E2 (motivo)", ou caminho de teste legado sem ID; ou "nada">
- **Revisões:** <"revisada após LA2612161430-05: motivo", uma linha por revisão>

<!-- Arquivo: docs/specs/<area>/<prefixo>-NN-nome.md. O título começa pelo ID seguido de ponto: é por ele que
     o aceite.sh acha a spec. -->

## 1. Objetivo

<Uma frase. Se precisar de "e", são duas fatias.>

## 2. Projetos afetados

- `<projeto>`: <o que muda nele, em uma linha>

**Encaixe no código** (sistema que já tem código; lido do repositório na entrevista ou na fase A):

- Altera: `<arquivo ou módulo>` (<o quê>)
- Segue o padrão de: `<arquivo de uma fatia parecida>`
- Testes existentes que tocam este comportamento: `<arquivo>` (<IDs>)

<!-- Sistema novo, sem código ainda: "não se aplica". -->

## 3. Escopo

Entra:
- <item>

Não entra (detalhado na seção 11):
- <item>

## 4. Termos

Usa, sem redefinir: [`<termo>`](../../dominio.md#glossario).
Invariantes envolvidas: INV-NN.

<!-- Cada invariante listada aqui precisa de um teste que tenta violá-la, com o ID dela no nome. O aceite.sh confere. -->

<!-- Se precisou escrever uma definição aqui, pare: o termo vai para o dominio.md primeiro. -->

## 5. Comportamento

**Cenário: <nome>**
- Dado <estado inicial>
- Quando <ação>
- Então <resultado observável>

**Cenário: <caso de falha>**
- Dado ...
- Quando ...
- Então <erro esperado, com código ou mensagem>

## 6. Exemplos verificáveis

<!-- Fatia com cálculo, conversão, arredondamento ou dinheiro: tabela A, testada como unitário puro.
     Fatia sem cálculo: tabela B, testada como integração. Apague a que não se aplica.
     O teste de cada linha começa com "LA2612161430-07 E1", "LA2612161430-07 E2"... -->

**A. Exemplos numéricos**

| # | Entrada | Saída esperada | Tipo |
|---|---|---|---|
| E1 | | | normal |
| E2 | | | limite |
| E3 | | erro: <qual> | deve falhar |

**B. Estado antes e depois**

| # | Estado antes | Ação | Estado depois |
|---|---|---|---|
| E1 | | | |
| E2 | | | erro: <qual>, estado inalterado |

## 7. Contrato

<Endpoints com método, rota, entrada, resposta e erros. Ou assinatura das funções, quando for domínio puro.>

| Erro | Quando | Resposta |
|---|---|---|
| | | |

## 8. Dados

- Tabelas e colunas novas: <...>
- Migration: <o que precisa fazer, inclusive com dado existente>
- Ou: "nenhuma mudança de dados"

## 9. Interface

<!-- Fatia sem tela: "não se aplica, porque <motivo>". -->

**Tela: <nome>** (nova | alterada)
- Rota: `<rota>`
- Consome: `<MÉTODO /rota>` da seção 7
- Estados: vazio (<o que aparece>), carregando, erro (<mensagem por erro da seção 7>), sucesso
- Interações: <ação do usuário → efeito>
- Formulário: <campos, validação vem do mesmo schema do contrato>

## 10. Critério de aceite

<!-- Máximo de dez itens. Cada um verificável por máquina.
     Na esteira, esta lista é copiada para o /goal da fatia: escreva cada item como algo que uma saída de comando ou um teste demonstra. -->

<!-- Não repita aqui o que o aceite.sh já confere (exemplos testados, invariantes, ponta a ponta do caminho
     principal, lint, typecheck, testes afetados): no goal, cada item pede evidência, e item repetido vira
     teste rodado à mão. Escreva só o que é desta fatia. -->

- [ ] <item>

## 11. Fora de escopo

<Tudo que é plausível um agente acrescentar e não deve. Seja específico.>

- <ex.: soft delete>
- <ex.: importação em massa>
