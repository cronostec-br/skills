#!/usr/bin/env bash
# Suíte completa de todos os projetos (CMD_SUITE_COMPLETA do aceite.conf), uma vez por árvore.
# A fase C e o encerramento chamam este script em vez de rodar a suíte à mão: se nenhum projeto mudou desde a
# última suíte aprovada, ele responde do cache em segundos. Antes, a fase C rodava a suíte e o encerramento
# rodava de novo sobre o mesmo código.
#
# Uso: ./suite.sh [--dir <pasta com os projetos>] [projeto ...]
#   sem projetos: todos os PROJETOS do aceite.conf
# Termina com "SUITE OK" ou "SUITE FALHOU <projetos>". Árvore com alteração não commitada não usa nem grava cache.
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$(readlink "$0" 2>/dev/null || echo "$0")")" && pwd)"
RAIZ="${ESTEIRA_RAIZ:-$SCRIPT_DIR}"
CONF="$RAIZ/docs/esteira/aceite.conf"
[ -f "$CONF" ] || { echo "Falta $CONF"; exit 2; }
# shellcheck disable=SC1090
. "$CONF"
[ -n "${CMD_SUITE_COMPLETA:-}" ] || { echo "CMD_SUITE_COMPLETA vazio no aceite.conf"; exit 2; }

DIRP=""; ALVO=""
while [ $# -gt 0 ]; do
  case "$1" in
    --dir) DIRP="$2"; shift 2 ;;
    *) ALVO="$ALVO $1"; shift ;;
  esac
done
[ -n "$DIRP" ] || DIRP="$(dirname "$RAIZ")"
ALVO="${ALVO# }"; [ -n "$ALVO" ] || ALVO="$PROJETOS"

CACHE="$RAIZ/docs/esteira/cache"
TEMPOS="$RAIZ/docs/esteira/logs/tempos.tsv"
mkdir -p "$CACHE" "$RAIZ/docs/esteira/logs" 2>/dev/null

# A chave é a árvore de todos os projetos: o frontend testa contra a API, e vice-versa
CHAVE="suite"; SUJO=0
for P in $PROJETOS; do
  [ -d "$DIRP/$P" ] || continue
  CHAVE="$CHAVE-$(git -C "$DIRP/$P" rev-parse --short=12 'HEAD^{tree}' 2>/dev/null)"
  [ -n "$(git -C "$DIRP/$P" status --porcelain)" ] && SUJO=1
done

falhou=""
for P in $ALVO; do
  PD="$DIRP/$P"
  [ -d "$PD" ] || { echo "FALHA  $P: pasta $PD não existe"; falhou="$falhou $P"; continue; }
  marca="$CACHE/$CHAVE.$P"
  if [ "$SUJO" -eq 0 ] && [ -f "$marca" ]; then
    echo "OK     $P: suíte completa (cache: mesma árvore aprovada em $(cat "$marca"))"
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$(date '+%F %T')" "-" "suite" "$P" 0 cache >> "$TEMPOS"
    continue
  fi
  saida="$(mktemp)"; ini="$(date +%s)"
  if (cd "$PD" && bash -c "$CMD_SUITE_COMPLETA") > "$saida" 2>&1; then
    echo "OK     $P: suíte completa ($(( $(date +%s) - ini ))s)"; r=ok
    [ "$SUJO" -eq 0 ] && date '+%F %T' > "$marca"
  else
    echo "FALHA  $P: suíte completa"; tail -40 "$saida" | sed 's/^/       /'; r=falha; falhou="$falhou $P"
  fi
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$(date '+%F %T')" "-" "suite" "$P" "$(( $(date +%s) - ini ))" "$r" >> "$TEMPOS"
  rm -f "$saida"
done
[ "$SUJO" -eq 1 ] && echo "Aviso: há alteração não commitada; o resultado não foi guardado no cache."
if [ -z "$falhou" ]; then echo "SUITE OK"; exit 0; fi
echo "SUITE FALHOU${falhou}"; exit 1
