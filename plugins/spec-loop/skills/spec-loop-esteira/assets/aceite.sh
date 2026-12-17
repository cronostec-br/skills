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
# Testes da fatia: com CMD_TESTES_ARQUIVOS, só os arquivos que citam a fatia são passados ao runner. Filtrar só
# pelo nome (-t) carrega todos os arquivos de teste do projeto e, com banco por arquivo, clona um banco para
# cada um: o tempo cresce com o tamanho do sistema, não com o da fatia.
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
TEMPOS="$RAIZ/docs/esteira/logs/tempos.tsv"
mkdir -p "$RAIZ/docs/esteira/logs" 2>/dev/null
# Marcadores de teste pulado ou focado (vitest, jest, mocha, playwright). Configurável no aceite.conf.
TESTE_PULADO_RE="${TESTE_PULADO_RE:-\.(skip|todo|only|fixme)\(|(^|[^A-Za-z0-9_.])(xit|xdescribe|xtest|fit|fdescribe)\(}"
# Linha de asserção: removida ou alterada num teste que já existia, muda o que ele garante.
ASSERCAO_RE="${ASSERCAO_RE:-expect\(|assert[A-Za-z.]*\(|\.should[.(]|toMatchSnapshot|toMatchInlineSnapshot}"
# Arquivo de teste (para não mandar arquivo de apoio ao runner)
TESTE_ARQ_RE="${TESTE_ARQ_RE:-\.(test|spec)\.[cm]?[jt]sx?$}"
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

# Tempo de cada etapa, para a retrospectiva medir onde a fatia gasta (logs/ fica fora do git)
tempo() { # <rótulo> <segundos> <resultado>
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$(date '+%F %T')" "$F" "aceite-$FASE" "$1" "$2" "$3" >> "$TEMPOS" 2>/dev/null
}

roda() { # <rótulo> <pasta> <comando>
  local marca="$CACHE/$CHAVE.$(echo "$1" | tr -c 'a-zA-Z0-9' '_')" saida ini
  if [ "$SUJO" -eq 0 ] && [ -f "$marca" ]; then ok "$1 (cache: mesma árvore aprovada em $(cat "$marca"))"; tempo "$1" 0 cache; return; fi
  saida="$(mktemp)"; ini="$(date +%s)"
  if (cd "$2" && bash -c "$3") > "$saida" 2>&1; then
    ok "$1"; tempo "$1" "$(( $(date +%s) - ini ))" ok
    [ "$SUJO" -eq 0 ] && date '+%F %T' > "$marca"
  else
    falha "$1"; tempo "$1" "$(( $(date +%s) - ini ))" falha
    tail -20 "$saida" | sed 's/^/       /'
  fi
  rm -f "$saida"
}

# Arquivos de teste de um projeto que citam a fatia: <pasta do projeto> <diretórios> [e2e]
arquivos_da_fatia() {
  local pd="$1" dirs="$2" modo="${3:-}" d
  for d in $dirs; do
    [ -d "$pd/$d" ] || continue
    (cd "$pd" && grep -rlE "(^|[^A-Za-z0-9_-])$F([^0-9A-Za-z-]|$)" "$d" 2>/dev/null) \
      | grep -v -e '/node_modules/' -e '/dist/' | grep -E "$TESTE_ARQ_RE" \
      | { if [ "$modo" = e2e ]; then cat; else grep -v "^${E2E_DIR:-e2e}/" || true; fi; }
  done | sort -u | tr '\n' ' '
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

# 2b. Cada invariante citada na seção 4 tem um teste com o ID dela (o que tenta violá-la). Se ele de fato tenta
# violar, quem julga é o verificador; a existência é mecânica e falha aqui em segundos.
if [ -n "$SPEC" ]; then
  INVS="$(awk '/^## 4\./{s=1;next} /^## [0-9]+\./{s=0} s' "$SPEC" | grep -oE 'INV-([A-Z]{2,3}[0-9]{10}-)?[0-9]+' | sort -u)"
  for I in $INVS; do
    # shellcheck disable=SC2086
    if [ -n "$TODOS_TESTES" ] && grep -rqE "(^|[^A-Za-z0-9_-])$I([^0-9]|$)" $TODOS_TESTES 2>/dev/null; then ok "teste de $I existe"
    else falha "nenhum teste cita $I (o teste que tenta violá-la leva o ID dela no nome)"; fi
  done
fi

# Testes de outras fatias que esta pode alterar: linha "Substitui" do cabeçalho da spec e itens [substitui]
# do aprendizado da fatia (descobertos na implementação; a fase C os leva para a spec). Aceita "F03 E2",
# "LA2612161430-03 E2" e caminho de arquivo de teste legado, sem ID ("tests/legado/pedido.test.ts").
AP="$RAIZ/docs/esteira/aprendizados/$F.md"
SUBST_TXT=""
[ -n "$SPEC" ] && SUBST_TXT="$(grep -m1 -E '^\- \*\*Substitui:\*\*' "$SPEC")"
[ -f "$AP" ] && SUBST_TXT="$SUBST_TXT $(grep -E '^\- \[substitui\]' "$AP")"
SUBST_IDS="$(grep -oE "($ID_RE) E[0-9]+" <<< "$SUBST_TXT" | sort -u)"
SUBST_ARQS="$(grep -oE '[A-Za-z0-9_./-]+/[A-Za-z0-9_.-]+' <<< "$SUBST_TXT" | grep -E "$TESTE_ARQ_RE" | sort -u)"
[ -n "$SUBST_IDS$SUBST_ARQS" ] && echo "       substitui: $(tr '\n' ' ' <<< "$SUBST_IDS $SUBST_ARQS")"
fora_do_substitui() { # lê IDs da entrada, devolve os que não estão no Substitui
  if [ -n "$SUBST_IDS" ]; then grep -vxF -f <(printf '%s\n' "$SUBST_IDS"); else cat; fi
}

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
  if [ -n "${CMD_TESTES_ARQUIVOS:-}" ]; then
    ARQS="$(arquivos_da_fatia "$PD" "$TESTES_DIRS")"
    if [ -n "${ARQS// }" ]; then roda "$P: testes da fatia ($F)" "$PD" "$CMD_TESTES_ARQUIVOS \"$F\" $ARQS"
    else ok "$P: nenhum arquivo de teste cita $F"; fi
  else
    roda "$P: testes da fatia ($F)" "$PD" "$CMD_TESTES_FATIA \"$F\""
  fi
  [ -n "${CMD_TESTES_AFETADOS:-}" ] && roda "$P: testes afetados desde a base" "$PD" "$CMD_TESTES_AFETADOS $BASE"
  roda "$P: lint" "$PD" "$CMD_LINT"
  roda "$P: typecheck" "$PD" "$CMD_TYPECHECK"
  if [ -n "${CMD_E2E_FATIA:-}" ] && [ -d "$PD/${E2E_DIR:-e2e}" ] && grep -rqE "test(\.[a-z]+)?\([\"'\`]$F([^0-9]|$)" "$PD/${E2E_DIR:-e2e}" 2>/dev/null; then
    roda "$P: ponta a ponta da fatia ($F)" "$PD" "$CMD_E2E_FATIA \"$F\" $(arquivos_da_fatia "$PD" "${E2E_DIR:-e2e}" e2e)"
  fi

  # 3b. Nenhum teste pulado ou focado acrescentado (um skip passa no runner e esconde o exemplo)
  # shellcheck disable=SC2086
  PULADOS="$(git -C "$PD" diff -U0 "$BASE"..HEAD -- $TESTES_DIRS 2>/dev/null | grep -E '^\+[^+]' | grep -E "$TESTE_PULADO_RE" | head -5)"
  if [ -z "$PULADOS" ]; then ok "$P: nenhum teste pulado ou focado"; else falha "$P: teste pulado ou focado acrescentado:"; sed 's/^/       /' <<< "$PULADOS"; fi

  # 4. Testes de outras fatias não foram renomeados, removidos nem tiveram asserção alterada, salvo o Substitui
  # shellcheck disable=SC2086
  OUTROS="$(git -C "$PD" diff -U0 "$BASE"..HEAD -- $TESTES_DIRS 2>/dev/null | grep -E '^-[^-]' | grep -oE "($ID_RE) E[0-9]+" | grep -v "^$F " | sort -u | fora_do_substitui | tr '\n' ' ')"
  ASSERCOES=""
  # shellcheck disable=SC2086
  for ARQ in $(git -C "$PD" diff --name-only "$BASE"..HEAD -- $TESTES_DIRS 2>/dev/null); do
    grep -qxF "$ARQ" <<< "$SUBST_ARQS" && continue
    # Linhas de asserção do arquivo original que saíram ou mudaram (número da linha na base)
    LINHAS="$(git -C "$PD" diff -U0 "$BASE"..HEAD -- "$ARQ" | awk -v re="$ASSERCAO_RE" '
      /^@@/ { split($2, a, ","); n = substr(a[1], 2) + 0; next }
      /^---/ { next }
      /^-/ { if ($0 ~ re) print n; n++ }')"
    [ -n "$LINHAS" ] || continue
    ORIGINAL="$(git -C "$PD" show "$BASE:$ARQ" 2>/dev/null)"
    # Dono de cada asserção: o ID de exemplo mais próximo acima dela (título do teste ou do describe)
    DONOS="$(for L in $LINHAS; do
      D="$(head -n "$L" <<< "$ORIGINAL" | grep -oE "($ID_RE) E[0-9]+" | tail -1)"
      echo "${D:-sem-id}"
    done | grep -v "^$F " | sort -u)"
    [ -n "$DONOS" ] || continue
    if grep -qx "sem-id" <<< "$DONOS"; then ASSERCOES="$ASSERCOES $ARQ (teste sem ID; declare o arquivo)"; fi
    RESTO="$(grep -vx "sem-id" <<< "$DONOS" | fora_do_substitui | tr '\n' ' ')"
    [ -n "${RESTO// }" ] && ASSERCOES="$ASSERCOES $ARQ ($RESTO)"
  done
  if [ -z "$OUTROS$ASSERCOES" ]; then ok "$P: testes de outras fatias intactos"
  else
    [ -n "$OUTROS" ] && falha "$P: testes de outras fatias renomeados ou removidos: $OUTROS"
    [ -n "$ASSERCOES" ] && falha "$P: asserção de teste existente alterada:$ASSERCOES"
    echo "       mudança de comportamento existente é legítima só declarada: \"- [substitui] <ID> E<n>: motivo\" (ou o caminho do arquivo de teste sem ID) no aprendizado da fatia"
  fi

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
# 5b. Fatia com tela (seção 9) tem ponta a ponta do caminho principal, quando o projeto usa ponta a ponta
if [ -n "$SPEC" ] && [ -n "${CMD_E2E_FATIA:-}" ] \
   && awk '/^## 9\./{s=1;next} /^## [0-9]+\./{s=0} s' "$SPEC" | grep -qE '^\*\*Tela:'; then
  E2E_ACHADO=""
  for P in $PROJETOS; do
    [ -d "$DIRP/$P/${E2E_DIR:-e2e}" ] || continue
    [ -n "$(arquivos_da_fatia "$DIRP/$P" "${E2E_DIR:-e2e}" e2e | tr -d ' ')" ] && E2E_ACHADO="$P"
  done
  if [ -n "$E2E_ACHADO" ]; then ok "ponta a ponta da fatia existe ($E2E_ACHADO)"
  else falha "a seção 9 tem tela, mas nenhum teste em ${E2E_DIR:-e2e}/ cita $F (caminho principal)"; fi
fi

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
if [ -s "$AP" ]; then ok "aprendizado registrado"; else falha "falta $AP (ou a linha \"Sem aprendizado: <motivo>\")"; fi

# 8. Verificação aprovada registrada (fora do modo --sem-verificacao, que roda junto com o verificador)
if [ "$SEM_VERIFICACAO" -eq 1 ]; then
  if [ "$falhas" -eq 0 ]; then echo "TESTES OK $F (verificação à parte; o aceite completo vem depois dela)"; exit 0; fi
  echo "TESTES FALHARAM $F ($falhas falhas)"; exit 1
fi
if jq -e '.verificacao == "APROVADA"' "$ESTADO_F" > /dev/null 2>&1; then ok "verificação aprovada"; else falha "verificação não registrada como APROVADA em $ESTADO_F"; fi
# A aprovação vale para o código que o verificador viu: qualquer commit depois dela exige verificar de novo.
if [ "$FASE" = "b" ]; then
  for P in $AFETADOS; do
    [ -d "$DIRP/$P" ] || continue
    VC="$(jq -r --arg p "$P" '.verificacao_aprovada_commit[$p] // empty' "$ESTADO_F" 2>/dev/null)"
    HEAD_P="$(git -C "$DIRP/$P" rev-parse HEAD 2>/dev/null)"
    if [ -n "$VC" ] && [ "$HEAD_P" = "$(git -C "$DIRP/$P" rev-parse "$VC^{commit}" 2>/dev/null)" ]; then ok "$P: verificação aprovada no commit atual"
    else falha "$P: verificação aprovada não corresponde ao HEAD (verificacao_aprovada_commit.$P = ${VC:-vazio}); verifique de novo o que mudou"; fi
  done
fi

if [ "$falhas" -eq 0 ]; then echo "ACEITE OK $F"; exit 0; fi
echo "ACEITE FALHOU $F ($falhas falhas)"; exit 1
