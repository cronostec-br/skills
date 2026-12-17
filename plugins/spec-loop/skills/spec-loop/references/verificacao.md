# Verificação em sessão limpa (passo 4 do loop)

Quem implementou não verifica. O verificador é uma sessão nova, sem a conversa da implementação, porque essa conversa carrega as justificativas que fazem um erro parecer certo.

## O que o verificador recebe

- A spec da fatia
- O `dominio.md`
- O `AGENTS.md` do projeto
- A ADR relevante, se a spec citar uma
- O diff da fatia (ou acesso ao repositório na branch)

Não recebe: a conversa da implementação, resumo de quem implementou, nem explicação de "por que ficou assim".

## O que ele faz, nesta ordem

1. **Freios.** Lint, typecheck, testes do nível 2 (afetados pelo diff da fatia) e o ponta a ponta da fatia. Ver `testes.md`. **Na esteira, quem roda é o `aceite.sh --sem-verificacao`, na mesma mensagem que o verificador**, e o orquestrador consolida: o verificador não roda a suíte e escreve `Freios: no aceite.sh`. Ele só roda um teste isolado (um arquivo, ou `-t "LA2612161430-07 E3"`) quando precisa provar um exemplo ou uma invariante que a leitura não prova. Fora da esteira, sem aceite, o verificador roda os freios; falhou, reprova e para aqui.
2. **Exemplos.** Para cada linha da seção 6 da spec, encontra o teste correspondente pelo nome (`LA2612161430-07 E1`, `LA2612161430-07 E2`...) e confirma que ele testa exatamente aquela entrada e aquela saída. Teste ausente, teste que afrouxa o valor esperado ou teste que mocka o próprio cálculo conta como falha.
3. **Critério de aceite.** Item por item, com evidência (arquivo, linha, saída de comando).
4. **Entrega a mais.** Procura no diff qualquer comportamento, campo, tabela, endpoint ou tela que a spec não pede. Item listado em "Fora de escopo" implementado é falha grave.
5. **Vocabulário.** Procura no diff nomes novos (tabela, coluna, classe, função pública, rota) que não correspondem a termo do `dominio.md`. Sinônimo proibido usado é falha.
6. **Invariantes.** Para cada INV citada na seção 4 da spec, confirma que o teste com o ID dela de fato tenta violá-la (a existência do teste o `aceite.sh` já confere).
7. **Interface.** Cada tela da seção 9 existe, trata os estados listados e consome os endpoints indicados. A existência do ponta a ponta do caminho principal o `aceite.sh` confere; aqui, se ele percorre o caminho certo.
8. **Comportamento substituído.** Teste de outra fatia com asserção alterada só vale se a spec ou o aprendizado da fatia declara em "Substitui", e o novo valor segue a regra nova. Alterado sem declarar é falha.

Em fatia marcada como crítica, a skill `spec-loop-esteira` roda esta verificação com várias lentes em paralelo.

**A aprovação vale para um commit.** Quem chamou o verificador grava, com a aprovação, o commit verificado de cada projeto (`verificacao_aprovada_commit`). Commit novo depois disso, mesmo pequeno, exige reverificar o que mudou; o `aceite.sh` reprova se o HEAD não for o aprovado.

**Reverificação.** Com uma base (`verificacao_commit` por projeto), o verificador olha o diff dessa base até agora, os itens que reprovaram e o que esse diff tocar, não a fatia inteira de novo.

## Quando reprova

Qualquer item dos passos 1 a 8 em falha. Não existe "aprovado com ressalvas": ou a ressalva vira item a corrigir, ou não era ressalva.

O verificador não corrige o código. Ele relata. A correção volta para a implementação, e a verificação seguinte é de novo em sessão limpa.

## Prompt para o verificador

```
Você vai verificar a implementação de uma fatia. Você não escreveu este código
e não tem acesso à conversa de quem escreveu. Isso é intencional.

Anexos: spec da fatia, dominio.md, AGENTS.md, [ADR], diff.

Siga references/verificacao.md da skill spec-loop, passos 1 a 8, nesta ordem.
Não corrija nada. Não suponha intenção: se a spec não pede, é entrega a mais.
Responda no formato de relatório abaixo.
```

## Formato do relatório

```
Fatia: NN. <nome>
Resultado: APROVADA | REPROVADA

1. Freios: no aceite.sh | ok | falha (<comando>: <erro>)
2. Exemplos: E1 ok | E2 falha (<motivo>) | ...
3. Critério de aceite:
   - [x] <item> (<evidência>)
   - [ ] <item> (<o que falta>)
4. Entrega a mais: nenhuma | <o quê, onde>
5. Vocabulário: ok | <nome no código> não está no domínio
6. Invariantes: INV-NN ok | INV-NN sem teste
7. Interface: ok | <tela, estado ou teste faltando>
8. Substituído: nada | ok | <teste alterado sem declarar>

Para corrigir:
- <lista objetiva>
```
