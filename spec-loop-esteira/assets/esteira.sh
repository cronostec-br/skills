#!/usr/bin/env bash
# Esteira spec-loop. Só termina com o sistema concluído.
# Cada ciclo é uma onda de fatias independentes:
#   fase A: planeja a onda, refina as specs com o aprendizado, escreve os goals, cria os worktrees
#   fase B: um /goal por fatia, em paralelo, cada um no seu worktree; parada = aceite da fatia
#   fase C: integra uma a uma, aplica o aprendizado e propaga para as próximas specs
# Todo o estado fica em docs/esteira/ da raiz. Pode interromper e rodar de novo.
set -uo pipefail

RAIZ="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "Rode dentro do repositório."; exit 1; }
cd "$RAIZ" || exit 1

MODELO="${ESTEIRA_MODELO:-sonnet}"
ADVISOR="${ESTEIRA_ADVISOR:-opus}"
PERMISSAO="${ESTEIRA_PERMISSAO:-auto}"
MAX="${ESTEIRA_MAX_CICLOS:-100}"
DIR="$RAIZ/docs/esteira"
ESTADO="$DIR/progresso.json"
LOGS="$DIR/logs"
SKILL="Use a skill spec-loop-esteira."

command -v claude >/dev/null || { echo "Claude Code não encontrado."; exit 1; }
command -v jq >/dev/null || { echo "Instale o jq."; exit 1; }
TIMEOUT_CMD="$(command -v timeout || command -v gtimeout || true)"
[ -n "$TIMEOUT_CMD" ] || echo "Aviso: sem timeout/gtimeout, o limite de tempo por fatia não será aplicado."
mkdir -p "$DIR/goals" "$DIR/estado" "$DIR/aprendizados" "$LOGS"
export ESTEIRA_RAIZ="$RAIZ"

ADVISOR_STATUS="ativo"
if [ -n "${DISABLE_TELEMETRY:-}" ] || [ -n "${CLAUDE_CODE_DISABLE_ADVISOR_TOOL:-}" ]; then
  ADVISOR_STATUS="inativo"
  echo "Aviso: uma variável de ambiente desliga o advisor. A esteira vai decidir só pela política."
fi

ler() { jq -r "$1 // \"\"" "$ESTADO" 2>/dev/null || echo ""; }
fechadas() { jq '[.fatias[] | select(.status == "implementada" or .status == "bloqueada")] | length' "$ESTADO" 2>/dev/null || echo 0; }

# rodar <diretório> <rótulo> <minutos ou vazio> <prompt>
rodar() {
  local dir="$1" rotulo="$2" minutos="$3" prompt="$4" log="$LOGS/$2.log"
  echo "=== $(date '+%F %T') ===" >> "$log"
  if [ -n "$minutos" ] && [ -n "$TIMEOUT_CMD" ]; then
    (cd "$dir" && "$TIMEOUT_CMD" "${minutos}m" claude -p "$prompt" --model "$MODELO" --advisor "$ADVISOR" \
      --permission-mode "$PERMISSAO" --output-format stream-json --verbose >> "$log" 2>&1)
  else
    (cd "$dir" && claude -p "$prompt" --model "$MODELO" --advisor "$ADVISOR" \
      --permission-mode "$PERMISSAO" --output-format stream-json --verbose >> "$log" 2>&1)
  fi
}

# Custo da última execução registrada num log (linha "result" do stream-json)
custo_do_log() { grep '"type":"result"' "$1" 2>/dev/null | tail -1 | jq -r '.total_cost_usd // 0' 2>/dev/null || echo 0; }

somar_custo() { # <fatia> <valor>
  local arq="$DIR/estado/$1.json" tmp
  [ -f "$arq" ] || return 0
  tmp="$(mktemp)" && jq --argjson v "$2" '.custo_usd = ((.custo_usd // 0) + $v)' "$arq" > "$tmp" && mv "$tmp" "$arq"
}

if [ ! -f "$ESTADO" ]; then
  rodar "$RAIZ" "preparacao" "" "$SKILL Faça a preparação da esteira. Advisor: $ADVISOR_STATUS."
  [ -f "$ESTADO" ] || { echo "A preparação não criou $ESTADO. Veja $LOGS/preparacao.log."; exit 1; }
fi

ciclos_parados=0
for ((ciclo = 1; ciclo <= MAX; ciclo++)); do
  case "$(ler .situacao)" in
    concluida) echo "Sistema concluído. Relatório em docs/esteira/progresso.md e retrospectiva.md"; exit 0 ;;
    erro) echo "A esteira não pode seguir: $(ler .erro)"; exit 1 ;;
    orcamento_esgotado) echo "Orçamento total da política esgotado. Veja docs/esteira/progresso.md"; exit 1 ;;
  esac
  antes="$(fechadas)"

  # Fase A: planejar a onda
  rodar "$RAIZ" "ciclo$ciclo-fase-a" "" "$SKILL Execute a fase A. Advisor: $ADVISOR_STATUS."
  ONDA="$(ler '.onda | join(" ")')"

  if [ -z "$ONDA" ]; then
    rodar "$RAIZ" "encerramento" "" "$SKILL Execute o encerramento. Advisor: $ADVISOR_STATUS."
    continue  # o encerramento pode registrar fatia de correção; o laço confere de novo
  fi

  # Fase B: um goal por fatia, em paralelo
  echo "Ciclo $ciclo: onda $ONDA"
  slot=0; pids=""
  for F in $ONDA; do
    slot=$((slot + 1))
    WT="$(jq -r --arg f "$F" '.worktree // empty' "$DIR/estado/$F.json")"
    MIN="$(jq -r --arg f "$F" '.limite_minutos // empty' "$DIR/estado/$F.json")"
    if [ -z "$WT" ] || [ ! -f "$DIR/goals/$F.md" ]; then echo "Fase A não preparou $F."; continue; fi
    (
      export ESTEIRA_SLOT="$slot"
      rodar "$WT" "goal-$F" "$MIN" "/goal $(cat "$DIR/goals/$F.md")"
      somar_custo "$F" "$(custo_do_log "$LOGS/goal-$F.log")"
    ) &
    pids="$pids $!"
  done
  for p in $pids; do wait "$p"; done

  # Fase C: integrar
  rodar "$RAIZ" "ciclo$ciclo-fase-c" "" "$SKILL Execute a fase C (integração da onda). Advisor: $ADVISOR_STATUS."

  if [ "$(fechadas)" -gt "$antes" ]; then ciclos_parados=0; else ciclos_parados=$((ciclos_parados + 1)); fi
  if [ "$ciclos_parados" -ge 3 ]; then
    echo "Três ciclos sem fechar nenhuma fatia. Veja os logs em docs/esteira/logs/."
    exit 1
  fi
  echo "$(ler .resumo_curto)"
done

echo "Teto de $MAX ciclos atingido. Veja docs/esteira/progresso.md."
exit 1
