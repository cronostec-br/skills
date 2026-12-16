#!/usr/bin/env bash
# Aceite determinístico de uma fatia: confere o que não depende de julgamento.
# O julgamento (comportamento, entrega a mais, interface) é do verificador; este script não se convence com argumento.
#
# Workspace com vários repositórios: o repositório de specs (raiz da esteira, onde este script mora) e os
# projetos de código lado a lado (PROJETOS no aceite.conf). Cada projeto tem a sua base de commit.
#
# Uso: ./aceite.sh <id> --fase b|c [--sem-verificacao] [--dir <pasta com os projetos>] [--base <repo>=<hash>,<repo>=<hash>]
#   <id>: ID da fatia, LA2612161430-07 (iniciais + AAMMDDHHMM + sequência) ou o legado F07
#   fase b: onde o goal trabalhou (estado .pasta); base = .commit_inicio do estado
#   fase c: nos checkouts principais, depois do merge; base = .base_integracao do estado ou --base
#   --sem-verificacao: os freios (testes, lint, typecheck, ponta a ponta) e as conferências mecânicas, sem o
#     passo 8; roda em paralelo com o verificador, logo depois do commit. Termina com "TESTES OK", nunca com
#     "ACEITE OK": o aceite completo roda depois de gravar a verificação e sai do cache.
#
# Cache: testes, lint e typecheck aprovados ficam guardados pela árvore (conteúdo) de todos os projetos.
# Mesma árvore, mesmo resultado: o fechamento da fase B e a fase C de uma fatia cuja main não andou
# não rodam tudo de novo. Qualquer mudança de código, em qualquer projeto, invalida o cache.
set -uo pipefail

F="${1:?uso: aceite.sh <id> --fase b|c [--sem-verificacao] [--dir <pasta>] [--base repo=hash,...]}"; shift
# Os dois formatos de ID de fatia. O ID entra cru em padrões de busca, então só eles passam.
ID_RE='F[0-9]+|[A-Z]{2,3}[0-9]{10}-[0-9]{2,}'
[[ "$F" =~ ^($ID_RE)$ ]] || { echo "ID de fatia inválido: $F (esperado LA2612161430-07 ou o legado F07)"; exit 2; }
FASE="b"; BASE_ARG=""; DIRP=""; SEM_VERIFICACAO=0
while [ $# -gt 0 ]; do
  case "$1" in
    --fase) FASE="$2"; shift 2 ;;
    --sem-verificacao) SEM_VERIFICACAO=1; shift ;;
    --base) BASE_ARG="$2"; shift 2 ;;
    --dir) DIRP="$2"; shift 2 ;;
    *) echo "argumento desconhecido: $1"; exit 2 ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "$(readlink "$0" 2>/dev/null || echo "$0")")" && pwd)"
RAIZ="${ESTEIRA_RAIZ:-$SCRIPT_DIR}"
CONF="$RAIZ/docs/esteira/aceite.conf"
[ -f "$CONF" ] || { echo "Falta $CONF"; exit 2; }
# shellcheck disable=SC1090
. "$CONF"
ESTADO_F="$RAIZ/docs/esteira/estado/$F.json"
CACHE="$RAIZ/docs/esteira/cache"
SPECS_REPO="$(basename "$RAIZ")"

# Pasta que contém os projetos lado a lado
if [ -z "$DIRP" ] && [ "$FASE" = "b" ]; then
  DIRP="$(jq -r '.pasta // .worktree // empty' "$ESTADO_F" 2>/dev/null)"
fi
[ -n "$DIRP" ] || DIRP="$(dirname "$RAIZ")"
[ -d "$DIRP" ] || { echo "Pasta dos projetos não existe: $DIRP"; exit 2; }

base_de() { # <projeto>
  local p="$1" b=""
  if [ -n "$BASE_ARG" ]; then b="$(tr ',' '\n' <<< "$BASE_ARG" | grep "^$p=" | cut -d= -f2)"; fi
  if [ -z "$b" ]; then
    if [ "$FASE" = "c" ]; then b="$(jq -r --arg p "$p" '.base_integracao[$p] // empty' "$ESTADO_F" 2>/dev/null)"; fi
    [ -n "$b" ] || b="$(jq -r --arg p "$p" '.commit_inicio[$p] // empty' "$ESTADO_F" 2>/dev/null)"
  fi
  echo "$b"
}

falhas=0
ok()    { echo "OK     $1"; }
falha() { echo "FALHA  $1"; falhas=$((falhas + 1)); }

echo "Aceite de $F, fase $FASE, pasta $DIRP"

# 1. A spec existe
SPEC="$(grep -rlE "^# $F\." "$RAIZ/docs/specs" 2>/dev/null | head -1)"
if [ -n "$SPEC" ]; then ok "spec: ${SPEC#"$RAIZ"/}"; else falha "spec de $F não encontrada em docs/specs"; fi

# Projetos afetados: linha "Projetos afetados" do cabeçalho da spec, filtrada pelos PROJETOS
AFETADOS=""
if [ -n "$SPEC" ]; then
  LINHA="$(grep -m1 -E '^\- \*\*Projetos afetados:\*\*' "$SPEC")"
  for P in $PROJETOS; do grep -q "\`$P\`" <<< "$LINHA" && AFETADOS="$AFETADOS $P"; done
fi
AFETADOS="${AFETADOS# }"
[ -n "$AFETADOS" ] || AFETADOS="$PROJETOS"
echo "       projetos afetados: $AFETADOS"

# Chave do cache: fatia + árvore de todos os projetos (o frontend testa contra a API, e vice-versa)
CHAVE="$F"
for P in $PROJETOS; do
  [ -d "$DIRP/$P" ] && CHAVE="$CHAVE-$(git -C "$DIRP/$P" rev-parse --short=12 'HEAD^{tree}' 2>/dev/null)"
done
SUJO=0
for P in $PROJETOS; do [ -d "$DIRP/$P" ] && [ -n "$(git -C "$DIRP/$P" status --porcelain)" ] && SUJO=1; done
mkdir -p "$CACHE" 2>/dev/null

roda() { # <rótulo> <pasta> <comando>
  local marca="$CACHE/$CHAVE.$(echo "$1" | tr -c 'a-zA-Z0-9' '_')" saida
  if [ "$SUJO" -eq 0 ] && [ -f "$marca" ]; then ok "$1 (cache: mesma árvore aprovada em $(cat "$marca"))"; return; fi
  saida="$(mktemp)"
  if (cd "$2" && bash -c "$3") > "$saida" 2>&1; then
    ok "$1"
    [ "$SUJO" -eq 0 ] && date '+%F %T' > "$marca"
  else
    falha "$1"; tail -20 "$saida" | sed 's/^/       /'
  fi
  rm -f "$saida"
}

# Diretórios de teste de todos os projetos
TODOS_TESTES=""
for P in $PROJETOS; do for D in $TESTES_DIRS; do [ -d "$DIRP/$P/$D" ] && TODOS_TESTES="$TODOS_TESTES $DIRP/$P/$D"; done; done

# 2. Cada exemplo da seção 6 tem teste com o mesmo nome ("LA2612161430-07 E3 ...").
# A borda à esquerda impede que um ID achado dentro de outro (AB... dentro de XAB...) conte como teste.
if [ -n "$SPEC" ]; then
  EXEMPLOS="$(awk '/^## 6\./{s=1;next} /^## [0-9]+\./{s=0} s' "$SPEC" | grep -oE '^\| *E[0-9]+ *\|' | grep -oE 'E[0-9]+' | sort -u)"
  [ -n "$EXEMPLOS" ] || falha "seção 6 da spec sem exemplos"
  for E in $EXEMPLOS; do
    # shellcheck disable=SC2086
    if [ -n "$TODOS_TESTES" ] && grep -rqE "(^|[^A-Za-z0-9_-])$F $E([^0-9]|$)" $TODOS_TESTES 2>/dev/null; then ok "teste $F $E existe"; else falha "teste $F $E não encontrado"; fi
  done
fi

# 3 a 5, por projeto afetado
COMMIT_FATIA=0
for P in $AFETADOS; do
  PD="$DIRP/$P"
  BASE="$(base_de "$P")"
  if [ ! -d "$PD" ]; then falha "$P: pasta $PD não existe"; continue; fi
  if [ -z "$BASE" ]; then falha "$P: sem commit base"; continue; fi
  if [ ! -f "$PD/package.json" ] && [ -z "${CMD_TESTES_FATIA##npm*}" ]; then falha "$P: sem package.json"; continue; fi

  # 3. Testes da fatia, testes afetados pelo diff desde a base (nível 2), lint, typecheck e o ponta a ponta
  # da fatia. Os freios são todos daqui: o verificador só julga e não roda a suíte.
  roda "$P: testes da fatia ($F)" "$PD" "$CMD_TESTES_FATIA \"$F\""
  [ -n "${CMD_TESTES_AFETADOS:-}" ] && roda "$P: testes afetados desde a base" "$PD" "$CMD_TESTES_AFETADOS $BASE"
  roda "$P: lint" "$PD" "$CMD_LINT"
  roda "$P: typecheck" "$PD" "$CMD_TYPECHECK"
  if [ -n "${CMD_E2E_FATIA:-}" ] && [ -d "$PD/${E2E_DIR:-e2e}" ] && grep -rqE "test(\.[a-z]+)?\([\"'\`]$F([^0-9]|$)" "$PD/${E2E_DIR:-e2e}" 2>/dev/null; then
    roda "$P: ponta a ponta da fatia ($F)" "$PD" "$CMD_E2E_FATIA \"$F\""
  fi

  # 4. Testes de outras fatias não foram alterados nem removidos
  # shellcheck disable=SC2086
  OUTROS="$(git -C "$PD" diff -U0 "$BASE"..HEAD -- $TESTES_DIRS 2>/dev/null | grep -E '^-[^-]' | grep -oE "($ID_RE) E[0-9]+" | grep -v "^$F " | sort -u | tr '\n' ' ')"
  if [ -z "$OUTROS" ]; then ok "$P: testes de outras fatias intactos"; else falha "$P: testes de outras fatias alterados ou removidos: $OUTROS"; fi

  # 5. Tudo commitado
  if [ -z "$(git -C "$PD" status --porcelain)" ]; then ok "$P: árvore limpa"; else falha "$P: há alterações não commitadas"; fi
  # Saída lida inteira antes do grep: com pipefail, o grep -q fecharia o pipe e o SIGPIPE do git log
  # viraria falha (F73).
  ASSUNTOS="$(git -C "$PD" log --format=%s "$BASE"..HEAD)"
  if grep -qE "^$F:" <<< "$ASSUNTOS"; then ok "$P: commit da fatia"; COMMIT_FATIA=1; fi
done
for P in $PROJETOS; do
  grep -qw "$P" <<< "$AFETADOS" && continue
  [ -d "$DIRP/$P" ] || continue
  if [ -n "$(git -C "$DIRP/$P" status --porcelain)" ]; then falha "$P: alterações não commitadas em projeto não afetado"; fi
done
if [ "$COMMIT_FATIA" -eq 1 ]; then ok "commit da fatia presente"; else falha "nenhum commit \"$F: ...\" desde a base nos projetos afetados"; fi

# 6. Na fase B, documentos compartilhados não são tocados (aprendizado vai para o arquivo da fatia)
if [ "$FASE" = "b" ]; then
  DOCS="$(git -C "$RAIZ" status --porcelain -- docs ':(exclude)docs/esteira' | tr '\n' ' ')"
  INICIO_SPECS="$(jq -r --arg r "$SPECS_REPO" '.commit_inicio[$r] // empty' "$ESTADO_F" 2>/dev/null)"
  if [ -n "$INICIO_SPECS" ]; then
    DOCS="$DOCS$(git -C "$RAIZ" log --format= --name-only "$INICIO_SPECS"..HEAD -- docs ':(exclude)docs/esteira' 2>/dev/null | grep -v "^${SPEC#"$RAIZ"/}$" | sort -u | tr '\n' ' ')"
  fi
  DOCS="$(tr -s ' ' <<< "$DOCS" | sed 's/^ //;s/ $//')"
  if [ -z "$DOCS" ]; then ok "documentos compartilhados intactos"; else falha "fase B alterou documentos compartilhados: $DOCS"; fi
fi

# 7. Aprendizado registrado
AP="$RAIZ/docs/esteira/aprendizados/$F.md"
if [ -s "$AP" ]; then ok "aprendizado registrado"; else falha "falta $AP (ou a linha \"Sem aprendizado: <motivo>\")"; fi

# 8. Verificação aprovada registrada (fora do modo --sem-verificacao, que roda junto com o verificador)
if [ "$SEM_VERIFICACAO" -eq 1 ]; then
  if [ "$falhas" -eq 0 ]; then echo "TESTES OK $F (verificação à parte; o aceite completo vem depois dela)"; exit 0; fi
  echo "TESTES FALHARAM $F ($falhas falhas)"; exit 1
fi
if jq -e '.verificacao == "APROVADA"' "$ESTADO_F" > /dev/null 2>&1; then ok "verificação aprovada"; else falha "verificação não registrada como APROVADA em $ESTADO_F"; fi

if [ "$falhas" -eq 0 ]; then echo "ACEITE OK $F"; exit 0; fi
echo "ACEITE FALHOU $F ($falhas falhas)"; exit 1
