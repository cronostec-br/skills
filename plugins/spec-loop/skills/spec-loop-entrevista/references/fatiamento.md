# Fatiamento

## Regras

- **Vertical.** Cada fatia atravessa as camadas que precisa e entrega algo usável de ponta a ponta.
- **Cabe numa sessão.** Spec com mais de duas páginas, mais de dez critérios de aceite ou título com "e": quebre.
- **Ordem por risco.** A primeira fatia é a de maior incerteza do modelo, mesmo que fique feia.
- **Terceiro por último no empate.** Entre duas de risco parecido, primeiro a que não depende de ninguém de fora.
- **Fundação mínima primeiro.** Autenticação e a entidade central costumam ser a primeira ou a segunda, porque quase tudo depende delas. Mas fundação é a menor que destrava, não "toda a infraestrutura".

## IDs

- Cada fatia é `<prefixo>-NN`, com o prefixo da funcionalidade (ver "Identificadores" na `spec-loop`): `LA2612161430-01`, `LA2612161430-02`...
- A numeração segue a ordem da tabela no momento em que as specs são geradas. Reordenar depois muda a linha, nunca o ID.
- Nunca numere olhando a última fatia do repositório, nem continue a sequência legada (`F07`, `F08`...). A sequência é só desta funcionalidade.
- Dependência de fatia de outra funcionalidade usa o ID completo dela. Só dependa de fatia que já está no remoto: fatia que só existe no clone de outra pessoa pode mudar de ID ou desaparecer.

## Campos

Para cada fatia, defina:

- **Tamanho:** P (uma entidade, um fluxo simples), M (algumas regras, uma ou duas telas), G (cálculo relevante, várias telas, integração). Fatia que parece maior que G está grande demais.
- **Depende de:** só dependência real (precisa da tabela, do endpoint ou da tela da outra). Dependência fraca trava a esteira à toa.
- **Crítica:** sim quando mexe com dinheiro, permissão, dado sensível ou regra que, errada, gera prejuízo. Fatia crítica tem verificação multilente.
- **Consultores:** quais do squad opinam (só pesam em fatia crítica).
- **Área:** a área de domínio. Pesa no paralelismo: fatias da mesma área nunca rodam juntas.

## Pensando no paralelismo

A esteira roda ao mesmo tempo fatias independentes: áreas diferentes, tabelas diferentes na seção 8, e crítica conforme a linha "Crítica em paralelo" da política. Fatiar bem aumenta o paralelismo:

- Dependência só quando é real. Cada dependência falsa vira espera.
- Migration concentrada nas fatias que de fato mudam o modelo, em vez de espalhada.
- Áreas bem separadas no domínio. Área genérica ("geral", "core") junta fatias que poderiam correr em paralelo.

## Sistema que já tem código

Funcionalidade nova num sistema pronto quase sempre encosta no que existe. Para cada fatia, leia o código e preencha:

- **Encaixe no código** (seção 2 da spec): arquivos ou módulos que a fatia altera, um arquivo de fatia parecida como padrão, testes existentes que tocam o comportamento. É leitura sua, não pergunta.
- **Substitui** (cabeçalho): exemplos de outras fatias, ou testes legados sem ID, cujo comportamento a fatia muda. Cada um é decisão do humano: confirme na rodada ("hoje o desconto máximo é 10%, a F03 E2 testa isso; a nova regra substitui?").

Sem isso, a esteira descobre o encaixe explorando o repositório em cada sessão, e a mudança de comportamento aparece como teste antigo quebrado, que o aceite reprova.

## Nível de detalhe do rascunho

Specs em rascunho precisam ter objetivo, termos, comportamento, exemplos verificáveis, contrato em linhas gerais, interface e fora de escopo. A esteira refina cada uma antes de implementar, com o que as fatias anteriores ensinaram, então não vale gastar tempo polindo contrato de fatia distante. Os exemplos verificáveis, por outro lado, vêm completos: são decisão do humano e a esteira não inventa número.
