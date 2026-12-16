# Autonomia

O laço (fases A, B e C e encerramento) é 100% autônomo. **Nenhuma etapa pede, sugere ou espera decisão humana.** Quem decide é o agente, com o advisor quando a dúvida pesa e com a política como limite. Toda decisão vira registro (aprendizado, ADR, `progresso.md`) para o humano ler depois, nunca para ele responder antes.

## O que é proibido escrever

Em estado, aprendizado, bloqueio, `progresso.md` ou retrospectiva, nunca:

- "humano decide", "aguardando decisão", "o humano escolhe entre (a) e (b)", "precisa de validação";
- um `o_que_destrava` que seja uma escolha. Destrava é um fato externo ("credencial de sandbox do Asaas"), nunca uma decisão.

Achou duas opções? Escolha uma: a da política; senão, a mais simples; senão, a que o advisor recomendar. Registre a escolha e a descartada e siga.

## Problema interno nunca bloqueia

Interno é tudo que o próprio agente pode resolver com mais trabalho, outra abordagem ou uma decisão:

- reprovação do verificador, qualquer quantidade;
- limite de turnos, de tempo ou de retomadas do goal;
- erro de ferramenta, de ambiente ou de dependência;
- spec, domínio ou política ambíguos ou contraditórios;
- conflito de merge ou de aprendizados;
- aceite que não passa.

Problema interno sobe a **escada de escalonamento**. Ele nunca vira `bloqueada`.

## Escada de escalonamento

Cada degrau só é usado quando o anterior não resolveu. O estado da fatia guarda o degrau atual (`degrau`) e o histórico.

| Degrau | Quando | O que fazer |
|---|---|---|
| 0. Forma | Falha só de forma: texto, nome, comentário, README, mensagem, formatação, lint | Corrigir, commit e reverificar só a lente que apontou, a partir do `verificacao_commit`, com o `aceite.sh --sem-verificacao` na mesma mensagem. **Não conta como reprovação.** |
| 1. Correção | Reprovação de comportamento (regra, invariante, exemplo, segurança, estado de tela) | Devolver o relatório a quem implementou a camada. Na segunda, advisor antes de devolver. Reverificar só as lentes que reprovaram, a partir do `verificacao_commit`. |
| 2. Replanejar | Reprovações de comportamento chegaram ao limite da política (linha "Reprovações antes de bloquear" ou "antes de escalar") | Advisor com todos os relatórios. Novo plano para o que falha (reescrever a parte, trocar a abordagem, simplificar). Implementar e verificar de novo com todas as lentes, do zero. O contador de reprovações recomeça. |
| 3. Nova tentativa | O goal terminou sem aceite (tempo, turnos, retomadas, erro) | Na fase C: commit `LA2612161430-07: WIP, tentativa N` no branch, preservar o branch, fatia para `pronta`. A próxima tentativa **continua do branch** (mesmo `commit_inicio`), com o plano do advisor no goal. Nunca descartar o trabalho. |
| 4. Quebrar | Duas tentativas sem aceite | Quebrar a fatia em fatias menores (a política permite), cada uma com parte dos critérios e dos exemplos, sem perder nenhum. A primeira parte mantém o ID da original; as demais recebem os próximos números livres do mesmo prefixo (ver "Escopo, ordem e IDs" no `SKILL.md`). Ajustar dependências no arquivo de escopo da fatia; o código do branch vira ponto de partida da primeira parte. |
| 5. Simplificar | Uma parte quebrada ainda falha | Advisor e política: a leitura mais simples da spec que cumpre todos os critérios de aceite. Decisão estrutural registrada em ADR. |
| 6. Adiar | Nada acima resolveu | `status: adiada`, com o histórico. A fatia vai para o fim da fila, e as que dependem dela também. No encerramento, as adiadas rodam mais uma vez com todo o aprendizado acumulado. |

Política ambígua (como "Reprovações antes de bloquear: 3": a 3ª bloqueia, ou se toleram 3?) não para nada. Vale a leitura que mantém a esteira andando sem afrouxar a qualidade: o limite **dispara o degrau 2**, nunca um bloqueio. Registre a interpretação como decisão estrutural.

## Problema externo

Externo é o que nenhuma quantidade de trabalho resolve dentro do workspace: credencial, conta ou resposta real de terceiro, ou item do não escopo.

- **Terceiro indisponível:** dublê fiel à documentação em `docs/terceiros/` (é a política padrão). A fatia é implementada e aceita com o dublê; a premissa em aberto fica no `progresso.md`.
- **Parte da fatia cai no não escopo:** implementar a fatia sem essa parte e registrar.
- Só quando nem dublê nem recorte existem, a fatia fica `bloqueada`, com `motivo` e `destrava_com` factuais. As outras fatias seguem.

## Fim do laço

O laço sempre termina, e termina sem esperar ninguém:

- **`concluida`:** toda fatia `implementada` (com dublê onde a política manda) e a suíte completa passa.
- **`concluida_com_pendencias`:** sobraram fatias `adiada`, depois da rodada final, ou `bloqueada` por motivo externo. O `progresso.md` lista cada uma com o histórico da escada e o fato que falta. É um relatório, não uma pergunta.

Problema de ambiente que trava ciclos seguidos (Docker parado, dependência quebrada, arquitetura trocada, banco de teste fora do ar) é interno: o script roda uma sessão de diagnóstico que conserta o ambiente e segue.
