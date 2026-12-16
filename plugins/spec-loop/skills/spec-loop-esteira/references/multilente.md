# Verificação multilente

Para fatias marcadas como críticas. Fatia G não crítica tem verificador simples: tamanho é risco de prazo, não de dano, e cada lente a mais é uma sessão inteira relendo a fatia. Vários verificadores olham a mesma fatia, cada um com uma lente, e tentam derrubá-la.

## Lentes

Sempre:
- **Domínio:** regras, invariantes, exemplos, vocabulário.
- **Segurança:** permissões por ator, dado de um cliente vazando para outro, entrada não validada, segredo em log.
- **Interface:** estados das telas, mensagens de erro, consistência com o contrato.

Mais uma lente por consultor listado na spec (financeiro, integrações...).

## Como rodar

Depois do commit da fatia, numa mesma mensagem: `./aceite.sh LA2612161430-07 --fase b --sem-verificacao` e um subagente `verificador` por lente, preenchendo a linha de lente do template com o foco e o que procurar. Cada um segue o roteiro normal de verificação e reporta só falhas com evidência. **Nenhuma lente roda a suíte**: os freios (testes, lint, typecheck, ponta a ponta) são do aceite, que roda uma vez para todas. Lentes rodando os mesmos testes ao mesmo tempo, no mesmo banco e nas mesmas portas, multiplicavam o tempo e criavam instabilidade.

Reverificação depois de corrigir: o aceite e **só as lentes que reprovaram**, com o `verificacao_commit` (commit verificado por projeto, em `estado/LA2612161430-07.json`) como base do diff. Todas as lentes do zero só no degrau 2 de `autonomia.md` (replanejar).

O orquestrador consolida: une as falhas, remove duplicadas, e qualquer falha de qualquer lente reprova a fatia. Não existe voto: uma lente que acha problema real basta.

## Agent teams

O Claude Code tem times de agentes que conversam entre si, e verificação com lentes concorrentes é um bom uso deles. Mas o recurso é experimental e o time não sobrevive a uma retomada de sessão, então na esteira, que roda sem ninguém olhando, use subagentes em paralelo. Fora da esteira, numa revisão interativa de fatia crítica, o time é uma boa opção.
