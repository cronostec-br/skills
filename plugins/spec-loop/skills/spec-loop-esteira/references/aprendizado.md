# Aprendizado e propagação

Toda fatia ensina algo. O aprendizado é **registrado** na fase B, em `$ESTEIRA_RAIZ/docs/esteira/aprendizados/`, e **aplicado** na fase C, na integração. Essa separação existe porque fatias paralelas não podem editar o mesmo `dominio.md` ao mesmo tempo.

## Fase B: registrar

Em `$ESTEIRA_RAIZ/docs/esteira/aprendizados/LA2612161430-07.md`, um item por aprendizado, já classificado:

```markdown
# Aprendizados da LA2612161430-07

- [incremental] Termo `inscricao-pendente`: inscrição aguardando aprovação do administrador. Subdivide `inscricao`.
- [estrutural] INV-LA2612161430-04 nova: colaborador só consome crédito na aprovação. Advisor: sim. Alternativa descartada: consumir na inscrição e estornar.
- [substitui] F03 E2: <motivo>. Comportamento de outra fatia que esta muda e a spec não declarou. O `aceite.sh` libera o teste dela só com esta linha.
- [escada] (só se a fatia escalou) <degrau, motivo e decisão tomada>
- [bloqueio] (só bloqueio externo) <motivo e o fato externo que destrava>
```

Sem aprendizado: uma linha `Sem aprendizado: <motivo>`. O `aceite.sh` exige o arquivo.

Decisões estruturais são tomadas na fase B, porque o código depende delas: consultar o advisor, conferir a política, decidir, aplicar no código e registrar aqui. Só o registro formal (ADR numerada, domínio) espera a integração.

## Classificação

**Incremental: aplica direto.**
- Termo novo que só especializa um existente, se a política permite.
- Cenário ou critério que faltava e decorre de regra existente.
- Exemplo derivado de regra existente, com o cálculo mostrado.
- Campo novo no contrato, sem mudar o que existe.
- Estado de tela não previsto.

**Estrutural: advisor, política, ADR.**
- Termo que muda, duplica ou divide um existente.
- Invariante nova, alterada ou removida.
- Fatia que precisa ser quebrada, criada ou reordenada.
- Biblioteca nova ou mudança de arquitetura.
- Mudança de contrato que quebra o que existe.

**Proibido: não se faz, e a fatia segue sem isso.**
- Item do não escopo: implementar a fatia sem a parte proibida e registrar.
- O que a política proíbe: escolher a alternativa permitida (advisor).
- Credencial, acesso ou resposta de terceiro inexistente: dublê, como manda a política. Só sem dublê possível a fatia fica `bloqueada` por fato externo.

Limite de reprovações, turnos, tempo ou orçamento da fatia **não é proibição nem bloqueio**: é problema interno e sobe a escada de `autonomia.md`.

## Fase C: aplicar

Para cada item do arquivo da fatia que está sendo integrada:

1. **Incremental:** atualizar `dominio.md` ou as specs. Invariante nova: `INV-<prefixo da fatia>-NN`, próximo número livre do prefixo.
2. **Estrutural:** criar a ADR com ID agora, `ADR-<prefixo da fatia>-NN` com o próximo número livre do prefixo (a integração é uma fatia por vez, então não há corrida), com a linha `Decidida por: esteira, fatia LA2612161430-07, advisor: sim|não`. Aplicar no domínio. Somar 1 em `decisoes_estruturais`; passando do limite da política, escrever o alerta de afastamento no topo do `progresso.md` e seguir.
3. **Substitui:** acrescentar à linha "Substitui" do cabeçalho da spec da fatia, com o motivo. Se a mudança contraria uma invariante ou um exemplo que o humano decidiu, é estrutural (item 2).
4. **Conflito com aprendizado de outra fatia da mesma onda** (mesmo termo com sentidos diferentes, invariantes incompatíveis): é decisão estrutural nova. Consultar o advisor e a política, decidir, e, se o código de uma das fatias ficou incompatível, registrar fatia de correção.

## Propagar

Depois de aplicar:

1. Listar o que mudou: termos, entidades, invariantes, endpoints, telas.
2. Procurar esses nomes nas specs com status `rascunho` ou `pronta`.
3. Atualizar cada spec atingida e acrescentar em "Revisões": `revisada após LA2612161430-07: <o que mudou>`.
4. Se a mudança cria ou remove dependência, ou muda a área de uma fatia, atualizar a tabela de escopo da funcionalidade da fatia (`docs/escopo/<prefixo>-<nome>.md`, ou a tabela legada do `escopo.md`). Isso muda as próximas ondas.

Não propagar para spec já implementada. Fatia pronta que ficou errada vira fatia de correção.
