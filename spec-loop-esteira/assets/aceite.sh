#!/usr/bin/env bash
# Aceite determinístico de uma fatia: confere o que não depende de julgamento.
# O julgamento (comportamento, entrega a mais, interface) é do verificador; este script não se convence com argumento.
#
# Uso: ./aceite.sh F07 --fase b|c [--base <commit>]
#   fase b: no worktree, ao fim do goal da fatia
#   fase c: no branch principal, depois do merge (base = commit anterior ao merge)
set -uo pipefail

F="${1:?uso: aceite.sh F07 --fase b|c [--base <commit>]}"; shift
FASE="b"; BASE=""
while [ $# -gt 0 ]; do
  case "$1" in
    --fase) FASE="$2"; shift 2 ;;
    --base) BASE="$2"; shift 2 ;;
    *) echo "argumento desconhecido: $1"; exit 2 ;;
  esac
done

RAIZ="${ESTEIRA_RAIZ:-$(git rev-parse --show-toplevel)}"
CONF="$RAIZ/docs/esteira/aceite.conf"
[ -f "$CONF" ] || { echo "Falta $CONF"; exit 2; }
# shellcheck disable=SC1090
. "$CONF"
ESTADO_F="$RAIZ/docs/esteira/estado/$F.json"
[ -z "$BASE" ] && BASE="$(jq -r '.commit_inicio // empty' "$ESTADO_F" 2>/dev/null)"
[ -n "$BASE" ] || { echo "Sem commit base para $F"; exit 2; }

falhas=0
ok()    { echo "OK     $1"; }
falha() { echo "FALHA  $1"; falhas=$((falhas + 1)); }
roda() {
  local saida; saida="$(mktemp)"
  if bash -c "$2" > "$saida" 2>&1; then ok "$1"; else falha "$1"; tail -20 "$saida" | sed 's/^/       /'; fi
  rm -f "$saida"
}

echo "Aceite de $F, fase $FASE, base $BASE"

# 1. A spec existe
SPEC="$(grep -rlE "^# $F\." docs/specs 2>/dev/null | head -1)"
if [ -n "$SPEC" ]; then ok "spec: $SPEC"; else falha "spec de $F não encontrada em docs/specs"; fi

# 2. Cada exemplo da seção 6 tem teste com o mesmo nome ("F07 E3 ...")
if [ -n "$SPEC" ]; then
  EXEMPLOS="$(awk '/^## 6\./{s=1;next} /^## [0-9]+\./{s=0} s' "$SPEC" | grep -oE '^\| *E[0-9]+ *\|' | grep -oE 'E[0-9]+' | sort -u)"
  [ -n "$EXEMPLOS" ] || falha "seção 6 da spec sem exemplos"
  for E in $EXEMPLOS; do
    # shellcheck disable=SC2086
    if grep -rqE "$F $E([^0-9]|$)" $TESTES_DIRS 2>/dev/null; then ok "teste $F $E existe"; else falha "teste $F $E não encontrado"; fi
  done
fi

# 3. Testes da fatia, lint e typecheck
roda "testes da fatia ($F)" "$CMD_TESTES_FATIA \"$F\""
roda "lint" "$CMD_LINT"
roda "typecheck" "$CMD_TYPECHECK"

# 4. Testes de outras fatias não foram alterados nem removidos
# shellcheck disable=SC2086
OUTROS="$(git diff -U0 "$BASE"..HEAD -- $TESTES_DIRS | grep -E '^-[^-]' | grep -oE 'F[0-9]+ E[0-9]+' | grep -v "^$F " | sort -u | tr '\n' ' ')"
if [ -z "$OUTROS" ]; then ok "testes de outras fatias intactos"; else falha "testes de outras fatias alterados ou removidos: $OUTROS"; fi

# 5. Tudo commitado e commit da fatia presente
if [ -z "$(git status --porcelain)" ]; then ok "árvore limpa"; else falha "há alterações não commitadas"; fi
if git log --format=%s "$BASE"..HEAD | grep -qE "^$F:"; then ok "commit da fatia"; else falha "nenhum commit \"$F: ...\" desde a base"; fi

# 6. Na fase B, documentos compartilhados não são tocados (aprendizado vai para o arquivo da fatia)
if [ "$FASE" = "b" ]; then
  DOCS="$(git diff --name-only "$BASE"..HEAD -- docs | grep -v -e "^$SPEC$" -e '^docs/esteira/' | tr '\n' ' ')"
  if [ -z "$DOCS" ]; then ok "documentos compartilhados intactos"; else falha "fase B alterou documentos compartilhados: $DOCS"; fi
fi

# 7. Aprendizado registrado
AP="$RAIZ/docs/esteira/aprendizados/$F.md"
if [ -s "$AP" ]; then ok "aprendizado registrado"; else falha "falta $AP (ou a linha \"Sem aprendizado: <motivo>\")"; fi

# 8. Verificação aprovada registrada
if jq -e '.verificacao == "APROVADA"' "$ESTADO_F" > /dev/null 2>&1; then ok "verificação aprovada"; else falha "verificação não registrada como APROVADA em $ESTADO_F"; fi

if [ "$falhas" -eq 0 ]; then echo "ACEITE OK $F"; exit 0; fi
echo "ACEITE FALHOU $F ($falhas falhas)"; exit 1
