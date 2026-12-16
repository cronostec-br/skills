# Changelog da skill spec-loop

## 2026-10-04

- Templates prontos para os cinco documentos em `assets/templates/` (spec de fatia, domínio, escopo, ADR, AGENTS.md). Motivo: a skill descrevia as seções só em prosa, o que gerava variação entre specs.
- `AGENTS.md` passa a ser o nome único do arquivo de convenções, com conteúdo mínimo definido. Motivo: a skill citava os dois sem deixar claro se eram a mesma coisa.
- Roteiro de verificação em sessão limpa em `references/verificacao.md`, com o que o verificador recebe, os seis passos, quando reprova, prompt e formato de relatório. Motivo: o passo 4 dizia "sessão limpa" sem dizer como verificar.
- Guia de adoção em projeto existente em `references/adocao.md`, e seção "Termos legados" no template de domínio. Motivo: a skill assumia projeto novo.
- Descrição ampliada com os termos de uso diário (fatia, loop, glossário, invariante, critério de aceite, verificação). Motivo: melhorar o acionamento.
- Exemplos verificáveis ganham identificador (E1, E2...) que o teste repete, para a verificação conseguir mapear linha a teste.

## 2026-10-04 (2)

- Fatia vertical obrigatória e nova seção 9, Interface, na spec (telas, estados, interações, endpoints consumidos). Motivo: specs precisam cobrir backend e frontend, e fatia horizontal é onde os dois divergem.
- Cabeçalho da spec com id, status, tamanho, dependências, criticidade e consultores; tabela de ordem das fatias com os mesmos campos; checklist "pronto para a esteira" no escopo. Motivo: a skill `spec-loop-esteira` lê o plano desses campos.
- Testes nomeados `F07 E3` e regra de onde cada tipo de exemplo é testado. Motivo: verificação mecânica e bateria que não cresce com o número de fatias.
- `references/testes.md` com os três níveis de teste e as regras de banco (modelo com hash, clone por arquivo, nunca recriar). Motivo: tempo de implementação crescendo a cada fatia porque o agente recriava o banco e rodava tudo sempre.
- `references/stacks/node-fastify-postgres/` com a implementação concreta dessas regras.
- Verificação ganhou o passo 7 (interface) e usa os níveis de teste.
- Seção "Skills irmãs" apontando para `spec-loop-entrevista` e `spec-loop-esteira`.

## 2026-10-04 (3)

- Comentário na seção 10 da spec: os critérios de aceite viram a condição do /goal da fatia na esteira, então cada item precisa ser demonstrável por saída de comando ou teste.

## 2026-10-04 (4)

- Testes prontos para execução paralela: modelo nomeado pelo hash, trava na construção, nome provisório até o fim, clones com prefixo da execução, limpeza só dos próprios clones. Regra geral em `references/testes.md`, implementação na referência de stack.
- `AGENTS.md` ganhou a seção "Execução paralela": portas e recursos por `ESTEIRA_SLOT`, estado da esteira sempre na raiz.

## 2026-10-15

- Verificação: na esteira, os freios (passo 1) são do `aceite.sh --sem-verificacao`, rodado junto com o verificador; o verificador não roda a suíte e aceita uma base de reverificação (`verificacao_commit`). Nível 2 dos testes passa para o `aceite.sh`, com o ponta a ponta da fatia.
- Testes: o nível 3 (suíte completa) roda só na integração, nunca dentro da fatia.

## 2026-12-16

- Identificadores sem sequência global, para várias pessoas especificarem ao mesmo tempo, cada uma no seu clone: cada funcionalidade ganha um prefixo (iniciais + `AAMMDDHHMM`, ex. `LA2612161430`) e fatias, ADRs e invariantes usam sequência local a ele (`LA2612161430-03`, `ADR-LA2612161430-01`, `INV-LA2612161430-02`). Motivo: `F08`, `0012` e `INV-09` eram "o próximo número", e duas pessoas criavam o mesmo antes de subir. IDs legados (`F07`, `0007`, `INV-07`) continuam válidos e não são renomeados.
- Escopo em dois níveis: `docs/escopo.md` só com o que vale para a versão e `docs/escopo/<prefixo>-<nome>.md` por funcionalidade, com recorte, não escopo, premissas e a tabela de fatias (template novo `escopo-funcionalidade.md`). Motivo: mesmo com IDs únicos, duas pessoas acrescentando linhas na mesma tabela geravam conflito de merge. A ordem entre funcionalidades é a do momento do prefixo, depois da tabela legada.
- `dominio.md`: termo novo entra na posição alfabética do glossário, para reduzir conflito entre acréscimos simultâneos.
