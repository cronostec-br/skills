# Fatiamento

## Regras

- **Vertical.** Cada fatia atravessa as camadas que precisa e entrega algo usável de ponta a ponta.
- **Cabe numa sessão.** Spec com mais de duas páginas, mais de dez critérios de aceite ou título com "e": quebre.
- **Ordem por risco.** A F01 é a de maior incerteza do modelo, mesmo que fique feia.
- **Terceiro por último no empate.** Entre duas de risco parecido, primeiro a que não depende de ninguém de fora.
- **Fundação mínima primeiro.** Autenticação e a entidade central costumam ser F01 ou F02, porque quase tudo depende delas. Mas fundação é a menor que destrava, não "toda a infraestrutura".

## Campos

Para cada fatia, defina:

- **Tamanho:** P (uma entidade, um fluxo simples), M (algumas regras, uma ou duas telas), G (cálculo relevante, várias telas, integração). Fatia que parece maior que G está grande demais.
- **Depende de:** só dependência real (precisa da tabela, do endpoint ou da tela da outra). Dependência fraca trava a esteira à toa.
- **Crítica:** sim quando mexe com dinheiro, permissão, dado sensível ou regra que, errada, gera prejuízo. Fatia crítica tem verificação multilente.
- **Consultores:** quais do squad opinam (só pesam em M, G ou crítica).
- **Área:** a área de domínio. Pesa no paralelismo: fatias da mesma área nunca rodam juntas.

## Pensando no paralelismo

A esteira roda ao mesmo tempo fatias independentes: áreas diferentes, no máximo uma com migration, nenhuma crítica. Fatiar bem aumenta o paralelismo:

- Dependência só quando é real. Cada dependência falsa vira espera.
- Migration concentrada nas fatias que de fato mudam o modelo, em vez de espalhada.
- Áreas bem separadas no domínio. Área genérica ("geral", "core") junta fatias que poderiam correr em paralelo.

## Nível de detalhe do rascunho

Specs em rascunho precisam ter objetivo, termos, comportamento, exemplos verificáveis, contrato em linhas gerais, interface e fora de escopo. A esteira refina cada uma antes de implementar, com o que as fatias anteriores ensinaram, então não vale gastar tempo polindo contrato de fatia distante. Os exemplos verificáveis, por outro lado, vêm completos: são decisão do humano e a esteira não inventa número.
