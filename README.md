# Skills da Cronostec

Catálogo (marketplace) de plugins com as skills que a Cronostec usa para desenvolver com agentes. Cada plugin fica na sua própria pasta dentro de `plugins/`.

## Plugins

| Plugin | O que traz |
| --- | --- |
| [`spec-loop`](plugins/spec-loop) | Método spec-loop: desenvolvimento orientado a specs, em loop, para projetos em que a maior parte do código é escrita por agente. Skills `spec-loop`, `spec-loop-entrevista` e `spec-loop-esteira`. |

## Instalação

### Claude Code

```
/plugin marketplace add cronostec-br/skills
/plugin install spec-loop@cronostec
```

Para receber as atualizações:

```
/plugin marketplace update cronostec
```

### Claude (app e Cowork)

Em **Customize > Plugins**, clique em **Add > Add marketplace > Add from a repository**, informe `cronostec-br/skills` e instale o plugin que quiser.

Tenha só uma cópia de cada skill instalada. Se você já tinha alguma dessas skills solta na sua conta ou na pasta de usuário, remova antes de instalar o plugin.

## Como usar o spec-loop

O método tem duas etapas. Você participa só da primeira: na **entrevista**, o sistema é especificado inteiro, com as suas decisões. Na **esteira**, ele é implementado fatia a fatia, sem ninguém acompanhando, e uma fatia só é dada como pronta quando os critérios de aceite dela passam em testes automatizados.

```
briefing ─► spec-loop-entrevista ─► domínio, decisões, escopo e specs das fatias
                                              │
                                              ▼
                              spec-loop-esteira, em loop, onda a onda:
                     planejar a onda ─► implementar cada fatia até o aceite passar ─► integrar e aprender
                                              │
                                              ▼
                                      sistema concluído
```

As três skills:

| Skill | Papel |
| --- | --- |
| `spec-loop-entrevista` | Faz as perguntas e gera tudo de que a esteira precisa. É a única etapa em que você trabalha. |
| `spec-loop-esteira` | Implementa todas as fatias de forma autônoma, em loop, até o sistema ficar pronto. |
| `spec-loop` | Define o padrão: formato dos documentos, regras de fatia e de teste. As outras duas se apoiam nela, e você também pode usá-la sozinha para trabalhar fatia a fatia à mão ou para adotar o método num projeto que já tem código. |

### Passo 1: preparar a pasta do projeto

A esteira trabalha com vários repositórios lado a lado numa mesma pasta, o **workspace**:

```
meu-sistema/
  meu-sistema-specs/       domínio, escopo, decisões, specs e o estado da esteira
  meu-sistema-api/         código do backend
  meu-sistema-frontend/    código do frontend
```

Crie a pasta e o repositório de specs. Os repositórios de código podem já ter código ou estar começando, mas cada um precisa de pelo menos um commit na branch principal, porque a esteira cria os branches das fatias a partir dele. Abra o Claude Code dentro do repositório de specs.

A entrevista também roda no app Claude: nesse caso, ela entrega os arquivos para você colocar no repositório de specs. A esteira roda só no Claude Code.

### Passo 2: escrever o briefing

O briefing é a sua explicação do sistema, em texto livre. Quanto mais concreto, menos perguntas vêm depois. Um bom briefing responde:

- **Problema e objetivo:** o que o sistema resolve e para quem.
- **Quem usa:** perfis de usuário e o que cada um pode fazer.
- **Fluxos principais:** o caminho do começo ao fim de cada uso importante.
- **Regras de negócio:** principalmente cálculos, prazos, limites e dinheiro, de preferência com números de exemplo.
- **O que fica de fora** desta versão.
- **Integrações:** sistemas externos, APIs e quem responde por eles.
- **Dados reais:** planilhas, relatórios ou exports do sistema atual. Anexe-os, porque viram a massa de teste.
- **Preferências técnicas:** stack, hospedagem, repositórios. Se não tiver preferência, diga, e a entrevista recomenda.

Exemplo de pedido:

```
Use a skill spec-loop-entrevista. Quero especificar um sistema de reembolso de despesas
para uma empresa de 80 pessoas. O colaborador lança a despesa com o comprovante, o gestor
aprova e o financeiro paga no fechamento do mês. Cada cargo tem um teto mensal
(analista R$ 800, gerente R$ 2.000)... Fica de fora nesta versão: adiantamento e viagem
internacional. Em anexo, a planilha que usamos hoje. Stack: Node, Postgres e React.
```

### Passo 3: responder à entrevista

A entrevista lê tudo o que você mandou e então pergunta em rodadas de até sete perguntas. Cada pergunta já vem com a recomendação dela, e você só confirma ou corrige. Ela nunca pergunta o que dá para descobrir lendo os arquivos. Quando aparecem duas palavras para a mesma coisa, ela para e fixa um termo só. Quando uma regra está vaga, ela inventa um caso de borda para testá-la.

Ela percorre doze temas fixos para que nada fique de fora: atores e permissões, vocabulário e entidades, regras e invariantes, fluxos, telas, integrações, dados existentes, stack, testes e dado real, o que fica fora da versão, a política de autonomia da esteira e o squad de agentes. Quando não sobra pergunta aberta, ela mostra um resumo do entendimento e só segue com a sua confirmação.

### Passo 4: o que a entrevista entrega

Com a sua confirmação, ela gera os arquivos abaixo. O `AGENTS.md` fica na raiz de cada projeto de código, e todo o resto vai para o repositório de specs.

| Arquivo | Conteúdo |
| --- | --- |
| `docs/dominio.md` | Glossário, entidades, invariantes numeradas (`INV-LA2612161430-01`) e estados. É o vocabulário que todo código e toda spec usam. |
| `docs/decisoes/` | Uma ADR por decisão de arquitetura (`ADR-LA2612161430-01-titulo.md`). |
| `docs/escopo.md` | O recorte da versão, o que fica de fora dela e o checklist "pronto para a esteira" do ambiente. |
| `docs/escopo/<prefixo>-<nome>.md` | Um por funcionalidade: o que entra e o que fica de fora, e a tabela de **fatias**, com ordem, tamanho (P, M, G), dependências e se a fatia é crítica. |
| `docs/politica-esteira.md` | O que a esteira pode decidir sozinha, os limites de tempo, de turnos e de orçamento, e quantas fatias rodam em paralelo. |
| `docs/specs/<area>/<prefixo>-NN-nome.md` | Uma spec por fatia. |
| `.claude/agents/` | O squad de agentes: backend, frontend, dados, verificador e consultores. |
| `AGENTS.md` | Os comandos de instalar, testar e rodar do projeto e as regras do método. |

**Fatia** é um pedaço vertical do sistema: atravessa dados, backend e tela, e entrega algo que se usa de ponta a ponta. Cabe numa sessão de trabalho. A ordem é por risco: as primeiras fatias são a fundação mínima (como autenticação e a entidade central) e a de maior incerteza, para revelar cedo se o modelo de domínio aguenta.

Cada spec de fatia tem duas seções que viram teste:

- **Exemplos verificáveis.** Numa fatia com cálculo, é uma tabela de entradas e saídas esperadas, cobrindo o caso normal, os limites e um caso que deve falhar. Numa fatia sem cálculo, são cenários com o estado antes e o estado depois. Esses números são decisão sua, e a esteira nunca os inventa.
- **Critério de aceite.** Uma lista de itens que uma máquina consegue verificar, sem nada subjetivo como "deve ser rápido".

Ao final, confira o checklist "pronto para a esteira" do `escopo.md` e o da funcionalidade. O que estiver faltando ali é com você, não com a esteira.

#### Identificadores e trabalho em equipe

Cada entrevista especifica uma **funcionalidade**, que recebe um prefixo com as iniciais de quem a abriu e o momento da criação (`AAMMDDHHMM`). Lucas Amaral, em 16/12/2026 às 14:30, abre a funcionalidade `LA2612161430`. Fatias, ADRs e invariantes dela usam esse prefixo, com uma sequência própria: `LA2612161430-01`, `ADR-LA2612161430-01`, `INV-LA2612161430-01`.

Assim, duas pessoas especificando funcionalidades diferentes ao mesmo tempo, cada uma no seu clone, nunca criam o mesmo ID, e cada funcionalidade escreve o próprio arquivo de escopo, sem conflito de merge na tabela de fatias. O único arquivo compartilhado é o `dominio.md`: ali, conflito significa duas pessoas mexendo no mesmo conceito, e quem resolve são vocês. A esteira roda as funcionalidades da mais antiga para a mais nova e respeita as dependências entre elas. Projetos que já usavam `F07`, `0007-titulo.md` e `INV-07` mantêm esses IDs.

### Passo 5: como o critério de aceite vira teste

Cada exemplo da spec tem um identificador (`E1`, `E2`...) e vira um teste automatizado com o mesmo nome. O exemplo `E3` da fatia `LA2612161430-07`, por exemplo, vira o teste `LA2612161430-07 E3 ...`. Assim a tabela da spec é, ao mesmo tempo, critério de aceite, teste e documentação, e dá para conferir linha a linha que tudo foi implementado.

Cada tipo de exemplo vira um tipo de teste, para a bateria continuar rápida mesmo com dezenas de fatias:

| Na spec | Vira |
| --- | --- |
| Exemplo numérico | Teste unitário da função de domínio, sem banco e sem HTTP |
| Cenário com estado antes e depois | Teste de integração com banco |
| Caminho principal da fatia | Um ou dois testes de ponta a ponta |

Uma fatia só é aceita quando duas provas independentes concordam:

1. **`aceite.sh`**: um script que confere mecanicamente que cada exemplo tem teste, que os testes da fatia e os afetados passam, e que lint, typecheck e o ponta a ponta estão verdes. Termina com `ACEITE OK LA2612161430-07`.
2. **Verificador**: um agente em sessão limpa, que não viu a implementação, compara o código com a spec. Ele reprova tanto o que faltou quanto o que foi entregue a mais, como algo do "fora de escopo".

### Passo 6: preparar e iniciar a esteira

Ainda no Claude Code, dentro do repositório de specs, peça:

```
Use a skill spec-loop-esteira e faça a preparação da esteira.
```

A preparação confere o checklist, copia os scripts (`esteira.sh`, `aceite.sh`, `suite.sh`, `esteira-worktree.sh`) para o repositório de specs, configura permissões e agentes e cria o arquivo de progresso.

Depois disso, inicie o laço no terminal. Ele roda por horas, então deixe-o desacoplado:

```bash
cd meu-sistema-specs
nohup ./esteira.sh > docs/esteira/logs/esteira.out 2>&1 < /dev/null & disown
```

Requisitos: Claude Code com `/goal`, `jq`, `git` e Docker de pé quando houver banco de teste. No macOS, instale também o `coreutils` para ter o `gtimeout`. Antes da primeira execução, leia os detalhes em [`execucao.md`](plugins/spec-loop/skills/spec-loop-esteira/references/execucao.md), principalmente a parte de pastas confiáveis.

### Passo 7: o que a esteira faz em loop

A entrevista define as fatias, a ordem e as dependências entre elas. Na hora de rodar, a esteira agrupa as fatias em **ondas**: as fatias de uma onda não dependem umas das outras e rodam ao mesmo tempo, cada uma no próprio worktree. Na prática, muitas ondas têm uma fatia só, porque o paralelismo depende das dependências, da área de domínio e da política. Cada onda passa por três fases:

1. **Planejar (fase A).** Escolhe as fatias que já podem rodar, refina as specs com o que as fatias anteriores ensinaram e transforma cada uma num `/goal` do Claude Code. A condição de parada do goal é o aceite da fatia.
2. **Implementar (fase B).** Para cada fatia, um agente implementa, roda os testes, chama o verificador e corrige o que for reprovado. Esse ciclo se repete **até o `aceite.sh` e o verificador aprovarem**. Se a fatia empaca, a esteira sobe uma escada: tenta de novo com um plano revisto, depois quebra a fatia, depois simplifica e, por último, adia. Ela nunca para para perguntar nada a você.
3. **Integrar (fase C).** Faz o merge de cada fatia aceita, roda a suíte completa quando necessário, registra no `dominio.md` e nas próximas specs o que a fatia ensinou e já planeja a onda seguinte.

O laço termina quando todas as fatias estão implementadas e a suíte completa passa. Nesse ponto ele grava um relatório final e uma retrospectiva. A esteira faz commits, branches e merges só na sua máquina e nunca faz push nem deploy. Revisar e publicar continua sendo com você.

### Passo 8: acompanhar, parar e retomar

- **Progresso:** `docs/esteira/progresso.md` mostra o percentual, a onda atual, a estimativa de término e o custo.
- **Logs:** em `docs/esteira/logs/`, com um arquivo por fatia e por fase.
- **Parar:** `kill $(cat docs/esteira/esteira.pid)`.
- **Funcionalidade nova num sistema já concluído:** especifique com a entrevista e rode `./esteira.sh` de novo. A esteira reabre só para as fatias novas.
- **Onde foi o tempo:** `docs/esteira/logs/tempos.tsv` registra cada sessão e cada etapa de teste.
- **Retomar:** rode `./esteira.sh` de novo. A esteira integra o que ficou aceito e recoloca na fila o que foi interrompido, sem perder trabalho.
- **`erro`:** a preparação encontrou algo faltando na entrevista. Resolva o que o log indica e rode de novo.
- **`orcamento_esgotado`:** o orçamento total da política acabou. Aumente o valor em `docs/politica-esteira.md` e rode de novo para continuar de onde parou.
- **Fim:** com `concluida`, leia `progresso.md` e `retrospectiva.md`. Com `concluida_com_pendencias`, o relatório lista cada fatia que ficou de fora e o fato externo que falta para ela, como uma credencial ou a resposta de um terceiro.

## Estrutura

```
.claude-plugin/marketplace.json     catálogo com a lista de plugins
plugins/
  spec-loop/
    .claude-plugin/plugin.json      manifesto do plugin
    skills/
      spec-loop/
      spec-loop-entrevista/
      spec-loop-esteira/
```

## Adicionando um plugin novo

1. Crie `plugins/<nome>/.claude-plugin/plugin.json` e coloque as skills em `plugins/<nome>/skills/<skill>/SKILL.md`.
2. Adicione o plugin na lista `plugins` de `.claude-plugin/marketplace.json`, com `"source": "./plugins/<nome>"`.

## Publicando uma nova versão

1. Altere as skills e registre a mudança no `CHANGELOG.md` da skill.
2. Suba o campo `version` no `plugin.json` do plugin e na entrada dele em `marketplace.json`.
3. Commit e push. Quem já instalou recebe a versão nova ao atualizar o marketplace.

## Desenvolvimento local

Para testar um plugin direto da pasta, sem instalar:

```
claude --plugin-dir ./plugins/spec-loop
```

## Licença

[MIT](LICENSE).
