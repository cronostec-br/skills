#!/usr/bin/env bash
# Esteira spec-loop. Só termina com o sistema concluído.
# Workspace com vários repositórios: este script mora na raiz do repositório de specs; os projetos de
# código ficam lado a lado na pasta-mãe (ver docs/esteira/aceite.conf).
# Cada ciclo é uma onda de fatias independentes:
#   fase A: planeja a onda, refina as specs com o aprendizado, escreve os goals, prepara onde cada goal trabalha
#   fase B: um /goal por fatia, em paralelo; parada = aceite da fatia
#   fase C: integra uma a uma, aplica o aprendizado e propaga; na mesma sessão, já planeja a próxima onda (fase A)
#           e, se não houver próxima onda, faz o encerramento
# Sistema já concluído e funcionalidade nova especificada depois: rodar de novo reabre a esteira só para ela.
# Todo o estado fica em docs/esteira/ do repositório de specs. Pode interromper e rodar de novo.
set -uo pipefail

RAIZ="$(cd "$(dirname "$0")" && git rev-parse --show-toplevel 2>/dev/null)" || { echo "Rode dentro do repositório de specs."; exit 1; }
cd "$RAIZ" || exit 1

DIR="$RAIZ/docs/esteira"
ESTADO="$DIR/progresso.json"
LOGS="$DIR/logs"
PIDF="$DIR/esteira.pid"
mkdir -p "$DIR/goals" "$DIR/estado" "$DIR/aprendizados" "$DIR/cache" "$LOGS"

# Uma esteira por vez: duas desmontariam o trabalho uma da outra
if [ -f "$PIDF" ] && kill -0 "$(cat "$PIDF")" 2>/dev/null; then
  echo "Já existe uma esteira rodando (pid $(cat "$PIDF")). Pare-a antes: kill $(cat "$PIDF")"; exit 1
fi
echo $$ > "$PIDF"
trap 'rm -f "$PIDF"' EXIT

# O computador não pode dormir, bloquear a tela nem suspender enquanto a esteira roda: um goal
# interrompido pelo sono perde a tentativa. A trava vive enquanto este processo viver.
if [ -z "${ESTEIRA_PERMITIR_SONO:-}" ]; then
  if command -v caffeinate >/dev/null; then
    # -d tela, -i ocioso, -m disco, -s sistema (na tomada), -u usuário ativo (adia bloqueio de tela)
    caffeinate -dimsu -w $$ &
  elif command -v systemd-inhibit >/dev/null; then
    systemd-inhibit --what=sleep:idle:handle-lid-switch --who=esteira --why="esteira spec-loop" \
      --mode=block tail --pid=$$ -f /dev/null &
  else
    echo "Aviso: sem caffeinate nem systemd-inhibit; desligue a suspensão do computador manualmente."
  fi
fi

ler() { jq -r "$1 // \"\"" "$ESTADO" 2>/dev/null || echo ""; }

# Modelo: variável de ambiente, senão o que a preparação gravou da política, senão o padrão
MODELO="${ESTEIRA_MODELO:-$(ler .modelo)}"; MODELO="${MODELO:-sonnet}"
ADVISOR="${ESTEIRA_ADVISOR:-$(ler .modelo_advisor)}"; ADVISOR="${ADVISOR:-opus}"
PERMISSAO="${ESTEIRA_PERMISSAO:-auto}"
MAX="${ESTEIRA_MAX_CICLOS:-100}"
SKILL="Use a skill spec-loop-esteira."

command -v claude >/dev/null || { echo "Claude Code não encontrado."; exit 1; }
command -v jq >/dev/null || { echo "Instale o jq."; exit 1; }
TIMEOUT_CMD="$(command -v timeout || command -v gtimeout || true)"
[ -n "$TIMEOUT_CMD" ] || echo "Aviso: sem timeout/gtimeout, o limite de tempo por fatia não será aplicado."
export ESTEIRA_RAIZ="$RAIZ"

ADVISOR_STATUS="ativo"
if [ -n "${DISABLE_TELEMETRY:-}" ] || [ -n "${CLAUDE_CODE_DISABLE_ADVISOR_TOOL:-}" ]; then
  ADVISOR_STATUS="inativo"
  echo "Aviso: uma variável de ambiente desliga o advisor. A esteira vai decidir só pela política."
fi
SUFIXO="Advisor: $ADVISOR_STATUS."

# Assinatura do avanço: muda quando alguma fatia muda de status ou de tentativa
avanco() { jq -c '[.fatias[] | [.id, .status, (.tentativas // 0)]]' "$ESTADO" 2>/dev/null | cksum; }

# rodar <diretório> <rótulo> <segundos ou vazio> <prompt> [args extras do claude]
rodar() {
  local dir="$1" rotulo="$2" segundos="$3" prompt="$4" log="$LOGS/$2.log"; shift 4
  echo "=== $(date '+%F %T') ===" >> "$log"
  local cmd=(claude -p "$prompt" "$@" --model "$MODELO" --advisor "$ADVISOR" --permission-mode "$PERMISSAO" --output-format stream-json --verbose)
  local ini rc; ini="$(date +%s)"
  if [ -n "$segundos" ] && [ -n "$TIMEOUT_CMD" ]; then
    (cd "$dir" && "$TIMEOUT_CMD" "${segundos}s" "${cmd[@]}" >> "$log" 2>&1); rc=$?
  else
    (cd "$dir" && "${cmd[@]}" >> "$log" 2>&1); rc=$?
  fi
  # Tempo de relógio de cada sessão, ao lado dos tempos de teste que o aceite.sh e o suite.sh gravam
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$(date '+%F %T')" "${ESTEIRA_FATIA:--}" "sessao" "$rotulo" \
    "$(( $(date +%s) - ini ))" "rc=$rc" >> "$LOGS/tempos.tsv"
  return "$rc"
}

# Goal de uma fatia, com retomada. Uma sessão -p pode sair limpa ("success") com o trabalho pela metade
# (turno terminado esperando algo, avaliador do /goal convencido cedo demais). Isso não é falha da fatia:
# retoma a mesma sessão, com o contexto, e reafirma o goal, dentro do mesmo limite de tempo.
# goal_da_fatia <fatia> <pasta> <minutos>
goal_da_fatia() {
  local F="$1" WT="$2" MIN="${3:-150}" EF="$DIR/estado/$1.json" LOG="$LOGS/goal-$1.log"
  local fim=$(( $(date +%s) + MIN * 60 )) rc st sid resto retomadas=0
  local goal; goal="/goal $(cat "$DIR/goals/$F.md")"
  rodar "$WT" "goal-$F" "$((MIN * 60))" "$goal"; rc=$?
  while :; do
    somar_custo "$F" "$(custo_do_log "$LOG")"
    st="$(jq -r '.status // ""' "$EF" 2>/dev/null)"
    [ "$st" = "aceita" ] || [ "$st" = "bloqueada" ] && break
    [ "$rc" -eq 124 ] && { marcar "$F" '.fim_goal = "limite de tempo"'; break; }
    [ "$(grep '"type":"result"' "$LOG" | tail -1 | jq -r '.subtype // ""' 2>/dev/null)" = "success" ] \
      || { marcar "$F" '.fim_goal = "erro"'; break; }
    [ "$retomadas" -ge 3 ] && { marcar "$F" '.fim_goal = "saiu sem aceite após 3 retomadas"'; break; }
    resto=$(( fim - $(date +%s) ))
    [ "$resto" -lt 120 ] && { marcar "$F" '.fim_goal = "limite de tempo"'; break; }
    sid="$(grep '"subtype":"init"' "$LOG" | tail -1 | jq -r '.session_id // empty' 2>/dev/null)"
    [ -n "$sid" ] || break
    retomadas=$((retomadas + 1))
    marcar "$F" ".retomadas = $retomadas"
    echo "$(date '+%F %T') $F saiu sem aceite; retomando a sessão ($retomadas)"
    rodar "$WT" "goal-$F" "$resto" "$goal" --resume "$sid"; rc=$?
  done
}

marcar() { # <fatia> <expressão jq>
  local arq="$DIR/estado/$1.json" tmp
  [ -f "$arq" ] || return 0
  tmp="$(mktemp)" && jq "$2" "$arq" > "$tmp" && mv "$tmp" "$arq"
}

custo_do_log() { grep '"type":"result"' "$1" 2>/dev/null | tail -1 | jq -r '.total_cost_usd // 0' 2>/dev/null || echo 0; }

somar_custo() { # <fatia> <valor>
  local arq="$DIR/estado/$1.json" tmp
  [ -f "$arq" ] || return 0
  tmp="$(mktemp)" && jq --argjson v "$2" '.custo_usd = ((.custo_usd // 0) + $v)' "$arq" > "$tmp" && mv "$tmp" "$arq"
}

if [ ! -f "$ESTADO" ]; then
  rodar "$RAIZ" "preparacao" "" "$SKILL Faça a preparação da esteira. $SUFIXO"
  [ -f "$ESTADO" ] || { echo "A preparação não criou $ESTADO. Veja $LOGS/preparacao.log."; exit 1; }
fi

# Reabertura: sistema concluído numa execução anterior. Uma funcionalidade especificada depois entra pela
# fase A; se não houver nada novo, a situação anterior volta e o script sai sem encerramento nem suíte.
REABERTA=""
case "$(ler .situacao)" in
  concluida|concluida_com_pendencias)
    REABERTA="$(ler .situacao)"
    jq '.situacao = "em_andamento" | .onda = []' "$ESTADO" > "$ESTADO.tmp" && mv "$ESTADO.tmp" "$ESTADO"
    echo "$(date '+%F %T') esteira $REABERTA reaberta: procurando funcionalidades novas"
    ;;
esac

ciclos_parados=0
for ((volta = 1; volta <= MAX; volta++)); do
  case "$(ler .situacao)" in
    concluida) echo "Sistema concluído. Relatório em docs/esteira/progresso.md e retrospectiva.md"; exit 0 ;;
    concluida_com_pendencias) echo "Sistema concluído com pendências (adiadas ou bloqueadas por fato externo). Veja docs/esteira/progresso.md"; exit 0 ;;
    erro) echo "A esteira não pode seguir: $(ler .erro)"; exit 1 ;;
    orcamento_esgotado) echo "Orçamento total da política esgotado. Veja docs/esteira/progresso.md"; exit 1 ;;
  esac
  antes="$(avanco)"

  # Fase A só quando a fase C anterior não deixou a onda planejada (primeira volta, retomada, falha)
  if [ -z "$(ler '.onda | join(" ")')" ]; then
    rodar "$RAIZ" "fase-a-$(date +%m%d-%H%M)" "" "$SKILL Execute a fase A. $SUFIXO"
  fi
  ONDA="$(ler '.onda | join(" ")')"
  CICLO="$(ler .ciclo)"

  if [ -z "$ONDA" ] && [ -n "$REABERTA" ] && [ "$volta" -eq 1 ]; then
    jq --arg s "$REABERTA" '.situacao = $s' "$ESTADO" > "$ESTADO.tmp" && mv "$ESTADO.tmp" "$ESTADO"
    echo "Nenhuma funcionalidade nova pronta para a esteira. Situação mantida: $REABERTA."
    exit 0
  fi
  if [ -z "$ONDA" ]; then
    rodar "$RAIZ" "encerramento" "" "$SKILL Execute o encerramento. $SUFIXO"
    continue  # o encerramento pode registrar fatia de correção; o laço confere de novo
  fi

  # Fase B: um goal por fatia, em paralelo
  echo "$(date '+%F %T') ciclo $CICLO: onda $ONDA"
  slot=0; pids=""
  for F in $ONDA; do
    slot=$((slot + 1))
    EF="$DIR/estado/$F.json"
    [ "$(jq -r '.status // ""' "$EF" 2>/dev/null)" = "aceita" ] && continue  # retomada: já terminou
    WT="$(jq -r '.pasta // .worktree // empty' "$EF" 2>/dev/null)"
    MIN="$(jq -r '.limite_minutos // empty' "$EF" 2>/dev/null)"
    if [ -z "$WT" ] || [ ! -d "$WT" ] || [ ! -f "$DIR/goals/$F.md" ]; then echo "Fase A não preparou $F."; continue; fi
    (
      export ESTEIRA_SLOT="$slot" ESTEIRA_FATIA="$F"
      goal_da_fatia "$F" "$WT" "$MIN"
    ) &
    pids="$pids $!"
  done
  for p in $pids; do wait "$p"; done

  # Fase C da onda e fase A da próxima, na mesma sessão (o contexto da integração já está carregado)
  rodar "$RAIZ" "ciclo$CICLO-fase-c" "" "$SKILL Execute a fase C (integração da onda) e, ao terminar, a fase A da próxima onda, na mesma sessão. Se a fase A não montar onda nenhuma, execute também o encerramento nesta sessão. $SUFIXO"

  if [ "$(avanco)" != "$antes" ]; then ciclos_parados=0; else ciclos_parados=$((ciclos_parados + 1)); fi
  # Ciclos sem avanço são problema de ambiente (interno): uma sessão conserta e a esteira segue.
  if [ "$ciclos_parados" -eq 3 ]; then
    echo "$(date '+%F %T') três ciclos sem avanço: diagnóstico do ambiente"
    rodar "$RAIZ" "diagnostico-$(date +%m%d-%H%M)" "" "$SKILL Três ciclos seguidos sem avanço. Diagnostique e conserte o ambiente pelos logs em docs/esteira/logs/ (Docker, banco de teste, dependências, arquitetura, permissões, estado inconsistente em docs/esteira/), com o advisor, sem perguntar nada a ninguém e sem apagar trabalho. Registre o que fez no progresso.md. $SUFIXO"
  fi
  if [ "$ciclos_parados" -ge 6 ]; then
    jq '.situacao = "erro" | .erro = "seis ciclos sem avanço, mesmo depois do diagnóstico; ver logs/diagnostico-*"' "$ESTADO" > "$ESTADO.tmp" && mv "$ESTADO.tmp" "$ESTADO"
    echo "Seis ciclos sem avanço, mesmo depois do diagnóstico. Veja docs/esteira/logs/."
    exit 1
  fi
  echo "$(ler .resumo_curto)"
done

echo "Teto de $MAX voltas atingido. Veja docs/esteira/progresso.md."
exit 1
