# Composição do squad

O squad é um conjunto de subagentes do Claude Code, um arquivo por agente em `.claude/agents/`. Eles não conversam entre si: cada um lê os artefatos (spec, domínio, contrato, diff) e produz artefatos. É o que mantém toda decisão escrita e o vocabulário no domínio. A esteira coordena a passagem entre eles.

## Fixos

| Agente | Faz | Ferramentas |
|---|---|---|
| `dados` | Migrations, models, seeds, fixture | leitura, escrita, terminal |
| `backend` | Regra de domínio, endpoints, contrato | leitura, escrita, terminal |
| `frontend` | Telas, estados, formulários, consumo do contrato | leitura, escrita, terminal |
| `verificador` | Verificação em sessão limpa, só relata | leitura e terminal, sem escrita |

Projeto sem frontend não gera `frontend`. Projeto sem banco não gera `dados`.

Fatias P e M não passam pelo squad: a própria sessão do goal implementa. O squad entra só em fatia G, porque cada passagem de bastão custa uma releitura de contexto. Consultores só opinam em fatia crítica. O verificador entra sempre. É a mesma regra da tabela "Peso proporcional ao tamanho" da `spec-loop-esteira`.

## Condicionais (consultores)

Gerados quando a entrevista mostrar a necessidade. Consultor só lê e recomenda; a recomendação vira item na spec ou ADR. Ele nunca escreve código.

| Gatilho na entrevista | Consultor |
|---|---|
| Integração com terceiro | `consultor-integracoes` |
| Dado sensível, permissões complexas, autenticação própria | `consultor-seguranca` |
| Relatórios, dashboards, consultas pesadas | `consultor-consultas` |
| Muitas telas, design system, tema por cliente | `consultor-interface` |
| Dinheiro, saldo, ledger, cobrança | `consultor-financeiro` |

Mantenha enxuto: quatro fixos e até três consultores. Cada agente a mais é uma passagem a mais, e cada passagem é um lugar onde algo se perde.

Cada spec lista no cabeçalho os consultores que opinam nela.

## Como gerar

Use os templates de `assets/squad/`. Preencha em cada um:

- o caminho dos documentos no workspace: domínio, specs, ADRs e política ficam em `<sistema>-specs/docs/`, nunca em `docs/` relativo ao projeto;
- a stack daquela camada, em poucas linhas;
- as convenções específicas que saíram da entrevista (padrão de formulário, tratamento de erro, nomenclatura de rota);
- para consultores, o foco e o que procurar.

O corpo de cada agente é curto. O que vale para todos fica no `AGENTS.md`, que todos leem.
