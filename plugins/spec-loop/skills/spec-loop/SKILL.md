---
name: "spec-loop"
description: "Método de desenvolvimento orientado a specs, em loop, para projetos em que a maior parte do código é escrita por agente. Use sempre que for escrever, revisar ou organizar escopo de versão, modelo de domínio (glossário, entidades, invariantes, estados), decisão de arquitetura (ADR), spec de fatia, AGENTS.md ou critério de aceite; ao planejar ou ordenar fatias; ao verificar uma implementação contra a spec; ao definir estratégia de testes ou acelerar a bateria de testes; ao adotar o método num projeto que já tem código; ou quando o usuário falar em fatia, loop, spec, domínio, invariante, vocabulário do projeto ou agente entregando demais, mesmo sem citar o nome da skill."
---

# Desenvolvimento orientado a specs, em loop

Método leve para projetos onde a maior parte do código é escrita por agente. O objetivo é que "pronto" seja verificável por máquina e que o vocabulário não desande ao longo dos loops.

## Arquivos desta skill

- `assets/templates/`: esqueleto de cada documento (`spec-fatia.md`, `dominio.md`, `escopo.md`, `escopo-funcionalidade.md`, `adr.md`, `AGENTS.md`). Ao criar qualquer um deles, parta do template.
- `references/verificacao.md`: como fazer o passo 4 do loop. Ler sempre que for verificar uma implementação.
- `references/adocao.md`: como começar num projeto que já tem código. Ler quando o projeto não nasceu com o método.
- `references/testes.md`: os três níveis de teste e as regras de banco. Ler ao escrever o `AGENTS.md` ou quando a bateria estiver lenta.
- `references/stacks/`: implementação concreta das regras de teste por stack. Ler só a pasta da stack do projeto.

## Skills irmãs

Esta skill é o padrão: documentos, formatos e regras. Duas skills o consomem:

- `spec-loop-entrevista`: entrevista o humano e gera domínio, escopo, política, squad e specs.
- `spec-loop-esteira`: implementa todas as fatias em sequência, sem humano, aprendendo entre elas.

Quando houver conflito, vale o que está aqui.

## Os quatro documentos

| Documento | Caminho | Ciclo de vida | Responde |
|---|---|---|---|
| Escopo | `docs/escopo.md` (a versão) e `docs/escopo/<prefixo>-<nome>.md` (uma funcionalidade) | vivo, revisado a cada fatia | o que entra, o que não entra, o que está pendurado em terceiro, e em que ordem |
| Modelo de domínio | `docs/dominio.md` | vivo, atualizado a cada loop | glossário, entidades, invariantes |
| Decisão de arquitetura | `docs/decisoes/ADR-<prefixo>-NN-titulo.md` | imutável depois de aceita | o porquê de uma escolha técnica |
| Spec de fatia | `docs/specs/<area>/<prefixo>-NN-nome.md` | descartável após implementada | o que implementar agora |

Não existe PRD. Num projeto onde quem escreve a spec, decide o produto e revisa o código é a mesma pessoa, o PRD não decide nada que os outros quatro não decidam, e ninguém o lê depois da primeira semana. O documento que explica problema e valor para vender ou apresentar existe à parte, é comercial, e não entra no loop.

Com mais de um projeto (ex.: uma API e dois frontends), os quatro ficam num repositório de documentação compartilhado. **A spec é da fatia, não do projeto:** um ID só (ver "Identificadores"), e o cabeçalho diz quais projetos ela afeta. Subpasta por área de domínio (área é estável), nunca por repositório (repositório muda). Nunca duplicar domínio entre repositórios.

## Identificadores

Várias pessoas especificam ao mesmo tempo, cada uma no seu clone, e só depois sobem para o remoto. Número sequencial colide nesse cenário: duas pessoas criariam a mesma "próxima" fatia, ADR ou invariante sem saber uma da outra. Por isso nenhum identificador depende de olhar qual é o último.

**Funcionalidade.** Cada entrevista especifica uma funcionalidade, que ganha um **prefixo** gerado uma vez e nunca alterado: as iniciais de quem a abre (2 ou 3 letras maiúsculas, sem acento) e o momento da criação em `AAMMDDHHMM`. Lucas Amaral, em 16/12/2026 às 14:30: `LA2612161430`. Para gerar: iniciais do `git config user.name`, confirmadas com a pessoa, e `date +%y%m%d%H%M`. Antes de usar, conferir que o prefixo não existe em `docs/` (nem no remoto, se houver); se existir, gerar de novo no minuto seguinte.

| O quê | Formato | Exemplo |
|---|---|---|
| Fatia | `<prefixo>-NN` | `LA2612161430-03` |
| ADR | `ADR-<prefixo>-NN` | `ADR-LA2612161430-01`, arquivo `docs/decisoes/ADR-LA2612161430-01-titulo.md` |
| Invariante | `INV-<prefixo>-NN` | `INV-LA2612161430-02` |
| Escopo da funcionalidade | `docs/escopo/<prefixo>-<nome>.md` | `docs/escopo/LA2612161430-reembolso.md` |
| Spec | `docs/specs/<area>/<prefixo>-NN-nome.md` | `docs/specs/financeiro/LA2612161430-03-aprovar-reembolso.md` |

- A sequência `NN` é local ao prefixo e a cada tipo: a fatia 01, a ADR 01 e a invariante 01 da mesma funcionalidade convivem. Só quem trabalha na funcionalidade cria números nela, então não há corrida.
- ADR e invariante levam o prefixo da funcionalidade que as criou, mesmo quando valem para o sistema inteiro. O prefixo diz de onde veio, não a que se aplica.
- Número nunca é reaproveitado nem renumerado. Reordenar fatias muda a posição na tabela, não o ID.
- **Legado:** projetos que já tinham `F07`, `0007-titulo.md` e `INV-07` mantêm esses IDs. Não renomeie: os testes, os commits e os branches citam o ID antigo. Só o que é criado a partir de agora usa prefixo.
- **Ordem entre funcionalidades:** primeiro a tabela legada do `escopo.md`, se existir; depois cada `docs/escopo/*.md` pelo momento do prefixo (os 10 dígitos, do mais antigo para o mais novo); dentro de cada arquivo, a ordem das linhas. Dependência entre funcionalidades é permitida (`Depende de: LA2612161430-02`) e vale mais que a ordem.

## O que entra no contexto da implementação

Classifique todo documento por uma pergunta só: o agente que vai implementar precisa dele em contexto?

| | Documento |
|---|---|
| Entra sempre | `dominio.md`, a spec da fatia, o `AGENTS.md` |
| Entra às vezes | a decisão de arquitetura relevante àquela fatia |
| Nunca entra | `escopo.md` e `docs/escopo/` |

Isso tem consequência prática na escrita. O que entra precisa ser **enxuto e sem ambiguidade**, porque custa contexto toda vez e porque frase vaga vira código errado: definição de uma linha, invariante numerada, zero enfeite. O que nunca entra pode ser prosa à vontade, porque não custa nada.

## Regra de ouro do vocabulário

Toda spec usa os termos do `dominio.md`, sem redefinir.

Termo novo aparecendo numa spec é sinal de que falta algo no domínio: pare, adicione lá primeiro, depois escreva a spec. Um conceito nunca é definido em dois lugares. É esta regra que impede o agente de criar três tabelas para a mesma coisa ao longo dos loops.

## Escopo

O escopo fica em dois níveis, para que duas pessoas especificando funcionalidades diferentes nunca editem o mesmo arquivo:

- **`docs/escopo.md`**, da versão: o recorte geral, o não escopo que vale para tudo e o checklist "pronto para a esteira" do ambiente (política, squad, `AGENTS.md`, fixture). Muda pouco e raramente.
- **`docs/escopo/<prefixo>-<nome>.md`**, um por funcionalidade: tudo que é dela, com as quatro seções abaixo. Só quem trabalha na funcionalidade edita o arquivo dela.

Projeto que já tinha a tabela de fatias no `escopo.md` a mantém lá. Funcionalidade nova vai para um arquivo novo. Templates: `escopo.md` e `escopo-funcionalidade.md`.

Quatro seções curtas no escopo da funcionalidade:

**Recorte**, em bullets: o que esta funcionalidade entrega.

**Não escopo**, com o motivo de cada item. Numa operação rica, o risco maior não é errar, é fazer demais: sem registro de "ficou de fora, de propósito, por este motivo", o item volta na conversa do mês seguinte e entra.

**Premissas em aberto**, cada uma com dono, o que ela destrava e desde quando está parada. É aqui que moram as dependências de terceiro.

**Ordem das fatias**, com o motivo de cada uma estar naquela posição. Isso absorve o papel de roadmap.

Não descreve tela, tabela nem tecnologia.

A ordem das fatias fica numa tabela com id (`LA2612161430-07`), status (`rascunho`, `pronta`, `em andamento`, `implementada`, `bloqueada`), tamanho (P, M, G) e "depende de". A esteira lê o plano de todas as tabelas, na ordem descrita em "Identificadores".

## dominio.md

**Glossário.** Cada termo com definição de uma linha e, quando útil, os sinônimos proibidos ("usar `oferta`, nunca `produto do fornecedor`").

**Entidades.** Nome, o que representa no mundo real, campos que importam, relacionamentos.

**Invariantes numeradas.** Regras que nunca podem ser violadas, no formato `INV-LA2612161430-01: ...` (ver "Identificadores"). Specs e testes referenciam pelo ID. ID nunca é reaproveitado.

**Estados e transições**, quando a entidade tiver ciclo de vida.

Não descreve tela, endpoint nem tecnologia. Escrito para ser lido por máquina e por gente com pressa.

## Decisão de arquitetura (ADR)

Uma decisão por arquivo, uma página. Título, data, status (proposta, aceita, ou substituída por `ADR-<prefixo>-NN`), contexto, decisão, consequências (inclusive as ruins) e alternativas descartadas com o motivo.

Decisão aceita não se edita: cria-se outra que a substitui. O histórico é o valor.

## Spec de fatia

Seções, nesta ordem:

O cabeçalho traz id (`LA2612161430-07`), status, tamanho, "depende de", se a fatia é crítica, quais consultores do squad ela envolve e o que ela **substitui**: os exemplos de outras fatias cujo comportamento ela muda. Funcionalidade nova em sistema pronto muda comportamento existente com frequência; sem a declaração, alterar o teste antigo é indistinguível de afrouxá-lo.

Em sistema que já tem código, a seção 2 traz o **encaixe no código**: os arquivos que a fatia altera, o arquivo de uma fatia parecida que serve de padrão e os testes existentes que tocam o comportamento. Quem especifica já leu o código para entrevistar; escrever isso evita que cada sessão da implementação e da verificação explore o repositório de novo.

1. **Objetivo**, uma frase.
2. **Projetos afetados**.
3. **Escopo**, o que entra e o que não entra.
4. **Termos**, links para o domínio, sem redefinir nada.
5. **Comportamento**, cenários no formato dado / quando / então.
6. **Exemplos verificáveis** (ver regra abaixo).
7. **Contrato**: endpoints, payloads e erros; ou assinatura das funções, quando for domínio puro.
8. **Dados**: tabelas e colunas novas, e o que a migration precisa fazer.
9. **Interface**: telas criadas ou alteradas, os estados de cada uma (vazio, carregando, erro, sucesso), as interações e quais endpoints da seção 7 cada tela consome.
10. **Critério de aceite**: lista de itens verificáveis por máquina.
11. **Fora de escopo**, explícito.

A seção 11 não é formalidade. O modo de falha mais comum de agente implementador não é errar, é entregar demais: ele lê "cadastro de produto" e acrescenta soft delete, importação em massa e tela de auditoria, porque tudo isso é plausível. O escopo barra na granularidade da versão e da funcionalidade; só a spec barra na granularidade da fatia, e ela é a que está em contexto na hora.

## Fatia vertical

Toda fatia atravessa as camadas que precisa (dados, backend, contrato, frontend) e entrega algo que se usa de ponta a ponta. Nunca "o backend do cadastro" numa fatia e "a tela do cadastro" em outra: é entre fatias horizontais que backend e frontend divergem sem ninguém perceber. Fatia sem tela (job, integração) deixa a seção 9 como "não se aplica" e diz por quê.

## A regra dos exemplos verificáveis

Em fatia que envolve cálculo, conversão, arredondamento ou dinheiro, **a spec termina numa tabela de exemplos numéricos** com entradas e saídas esperadas, cobrindo o caso normal, os limites e pelo menos um caso que deve falhar.

Cada linha tem um identificador (E1, E2...) e vira um caso de teste com nome começando por fatia e exemplo (`LA2612161430-07 E3 ...`), sem tradução. É isso que permite a verificação conferir linha a linha. A tabela é, ao mesmo tempo, critério de aceite, teste e documentação.

Prosa não especifica aritmética. Sem a tabela, o agente implementa uma interpretação plausível e errada, e o loop fecha com todo mundo achando que deu certo.

Em fatia sem cálculo, o equivalente obrigatório é a lista de cenários com o estado antes e o estado depois.

Onde cada coisa é testada importa tanto quanto o teste existir, porque decide se a bateria aguenta trinta fatias:

- Exemplo numérico: teste unitário da função de domínio, sem banco e sem HTTP.
- Estado antes e depois: teste de integração com banco, subindo só a parte do app daquela área.
- Ponta a ponta: só o caminho principal da fatia, um ou dois testes, nunca um por cenário.
- Invariante: o teste que tenta violá-la leva o ID dela no nome, ao lado do ID da fatia.

## Tamanho da fatia

Uma fatia cabe em uma sessão de trabalho e entrega algo demonstrável.

Se a spec passa de duas páginas, ou o critério de aceite passa de dez itens, ou o título precisa de um "e", quebre em duas.

## O loop

1. Escrever a spec.
2. Revisar a spec contra o `dominio.md`, procurando termo novo que deveria ser termo existente. No loop manual, este passo é humano. Na esteira, o humano já decidiu tudo na entrevista e a esteira faz esta revisão dentro da política.
3. Implementar.
4. Verificar contra os exemplos, **em sessão limpa**, sem o contexto de quem implementou. Agente que escreveu o código é péssimo juiz do próprio trabalho. O roteiro, o prompt e o formato do relatório estão em `references/verificacao.md`. Entrega a mais reprova tanto quanto entrega a menos.
5. Rodar com dado real, não só com fixture inventado.
6. **Atualizar o `dominio.md`** com o que o loop ensinou, e o escopo da funcionalidade se a ordem ou o recorte mudou.
7. Arquivar a spec.

O passo 6 não é opcional. Sem ele o modelo vira ficção em cinco fatias e o vocabulário desanda.

## Ordem das fatias

Por risco, não por módulo. A primeira fatia é a de maior incerteza, mesmo que fique feia, porque é ela que revela cedo se o modelo aguenta.

E, entre duas de risco parecido, primeiro a que não depende de terceiro (API externa, habilitação, parecer de especialista). O projeto não deve ficar refém de quem não responde e-mail.

## Dado real desde a primeira fatia

Montar um conjunto de dados de verdade (planilha, relatório, export do sistema atual) e usá-lo como fixture em todas as fatias. É o que impede o sistema de ficar certo no teste e errado na operação.

## Freios mínimos

Um `AGENTS.md` na raiz de cada projeto, lido antes de escrever código. Conteúdo mínimo: os comandos (instalar, lint, typecheck, teste, rodar com dado real), um mapa curto do código (módulo, o que mora ali, arquivo modelo), onde estão domínio, specs, decisões e fixtures, a stack em poucas linhas, as regras do método (vocabulário do domínio, nada fora de escopo, exemplo vira teste com o mesmo identificador, dependência nova exige ADR) e o que "pronto" significa. Template em `assets/templates/AGENTS.md`. Curto, porque entra em todo contexto.

E `lint`, `typecheck` e `test` rodando no pull request. Sem isso o loop não tem freio.

Freio não pode virar âncora. Rodar a bateria inteira a cada mudança, ou recriar o banco a cada execução, faz o tempo de cada fatia crescer com o número de fatias já feitas. O `AGENTS.md` diz o que rodar em cada momento (afetados durante, diff da fatia ao fechar, suíte completa só em gatilhos) e proíbe recriar o banco para testar. Regras completas em `references/testes.md`.

Convenção que vale escrever explicitamente: **comentário explica o porquê e a armadilha, não o quê.**

## Projeto que já tem código

Não documente o passado. Comece pelo `AGENTS.md`, extraia o `dominio.md` só das áreas que a próxima versão toca (com uma seção de termos legados mapeando nome do código para termo do domínio), escreva o `escopo.md` só da próxima versão, e faça a próxima mudança já como fatia. Detalhes em `references/adocao.md`.

## Não fazer

- Spec que descreve a implementação linha a linha. A spec diz o que precisa ser verdade, não como codar.
- Critério de aceite subjetivo ("deve ser rápido", "boa usabilidade").
- Redefinir termo que já existe no domínio.
- Spec grande demais "para aproveitar a viagem".
- Pular o passo 6 do loop.
- Duplicar o domínio em mais de um repositório.
- Organizar specs por repositório em vez de por área de domínio.
- Encher de contexto o que entra na implementação.
- Verificar na mesma sessão que implementou.
- Criar código novo com nome legado em vez do termo do domínio.
- Fatia horizontal (só backend, só tela).
- Rodar a suíte completa a cada mudança, ou recriar o banco para testar.
- Filtrar os testes da fatia só pelo nome, sem passar os arquivos ao runner.
- Mudar a asserção de teste de outra fatia sem declarar em "Substitui".
- Commitar teste com `.skip`, `.only` ou `.todo`.