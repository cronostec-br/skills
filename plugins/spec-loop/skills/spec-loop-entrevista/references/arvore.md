# Ramos fixos da árvore de decisões

A ordem é a ordem natural de dependência, mas a fronteira manda: pergunte o que já está destravado, seja de que ramo for. As perguntas são exemplos, não roteiro.

## 1. Atores e permissões

- Quem usa o sistema? Quem é interno e quem é cliente?
- O que cada ator pode ver e fazer? Existe hierarquia ou delegação (um ator concede poder a outro)?
- Existe ator que não faz login (sistema externo, job)?

## 2. Vocabulário e entidades

- Quais são as coisas do mundo real que o sistema controla? Qual o nome de cada uma no negócio?
- Onde duas palavras significam a mesma coisa? Onde uma palavra significa duas?
- Quais entidades têm ciclo de vida? Quais estados e o que faz mudar de um para outro?

## 3. Regras e invariantes

- O que nunca pode acontecer? (Saldo negativo, inscrição sem vaga, dado sem histórico.)
- Que cálculos o sistema faz? Para cada um: entradas, saída, arredondamento, e um exemplo numérico real.
- O que precisa de trilha de auditoria?

## 4. Fluxos principais

- Quais são as três a cinco jornadas que justificam o sistema existir?
- Em cada uma: quem começa, o que dispara, o que acontece em caso de erro.
- O que é síncrono e o que pode ser assíncrono (job, fila, e-mail)?

## 5. Telas e navegação

- Quais telas cada ator usa? Qual é a tela inicial de cada um?
- Em cada tela: o que aparece vazia, o que acontece em erro, quais ações existem.
- Existe identidade visual, design system ou tema por tipo de cliente?
- Mobile, desktop ou os dois?

## 6. Integrações e terceiros

- Com que sistemas externos conversa? Em que sentido o dado flui?
- O que acontece quando o terceiro está fora do ar?
- Já existe acesso (credencial, sandbox) ou é premissa em aberto? Quem é o dono?

## 7. Dados que já existem

- Existe sistema antigo, planilha ou export? Isso vira a fixture de dado real.
- Precisa migrar dado para produção? Com que regras de limpeza?
- Algum dado é sensível (documento, financeiro, saúde)?

## 8. Stack e infraestrutura

- Stack definida ou a escolher? Se o usuário tem uma stack de referência, use a dela.
- Onde roda, como faz deploy, quantos ambientes.
- Autenticação, armazenamento de arquivos, envio de e-mail.
- Cada escolha fechada vira ADR.

## 9. Testes e dado real

- Qual é a fixture de dado real e de onde vem?
- Há fluxos que precisam de teste de ponta a ponta além do caminho principal?
- Confirme os três níveis de teste e a regra de banco da `spec-loop` (`references/testes.md`).

## 10. Fora desta versão

- O que é tentador mas fica para depois? Por quê?
- Para cada item: registre o motivo. É isso que impede a esteira de implementar "porque parecia óbvio".

## 10a. Impacto no que já existe (sistema com código)

- Que comportamento que já funciona esta funcionalidade muda? Para cada um, qual exemplo ou teste existente deixa de valer? (Vira "Substitui" na spec.)
- O que precisa continuar exatamente igual? (Vira invariante ou cenário de não regressão.)
- Dados existentes precisam de migration com regra própria (preencher coluna nova, converter estado)?

## 11. Política de autonomia

O ramo que permite a esteira trabalhar sozinha. Ver `politica.md` para todas as perguntas e o template.

## 12. Composição do squad

Sai quase todo dos ramos anteriores. Ver `squad.md`. Pergunte só o que não dá para deduzir (por exemplo, se o usuário quer um consultor de segurança mesmo sem dado sensível).
