#!/usr/bin/env bash
# Prepara e desmonta o lugar onde o goal de uma fatia trabalha, num workspace com vários repositórios
# (o repositório de specs e os projetos lado a lado, ver aceite.conf).
#
#   ./esteira-worktree.sh links                 cria na raiz do workspace os links .claude, aceite.sh, CLAUDE.md
#   ./esteira-worktree.sh criar <id>            modo direto: branch esteira/<id> nos checkouts principais
#   ./esteira-worktree.sh criar <id> --isolada  modo isolado: pasta <workspace>/<nome>-esteira-<id> com um worktree por projeto
#   ./esteira-worktree.sh remover <id> [--manter-branch]
#                                               volta os checkouts para a branch principal (ou apaga a pasta isolada)
#                                               e apaga o branch esteira/<id>; com --manter-branch, o branch fica para a
#                                               próxima tentativa continuar dele (o trabalho nunca é descartado)
#
# <id> é o ID da fatia: LA2612161430-07 (iniciais + AAMMDDHHMM + sequência) ou o legado F07.
#
# Modo direto quando a onda tem uma fatia só: sem worktree, sem reinstalar dependências, merge trivial.
# Modo isolado só quando fatias rodam em paralelo.
# "criar" imprime em stdout o JSON {"pasta": "...", "isolada": bool, "commit_inicio": {"<repo>": "<hash>", ...}}.
set -uo pipefail

ACAO="${1:?uso: esteira-worktree.sh links | criar <id> [--isolada] | remover <id>}"
F="${2:-}"; MODO="${3:-}"
# O ID vira branch, nome de pasta e padrão de busca: só os dois formatos conhecidos passam
if [ -n "$F" ] && ! [[ "$F" =~ ^(F[0-9]+|[A-Z]{2,3}[0-9]{10}-[0-9]{2,})$ ]]; then
  echo "ID de fatia inválido: $F (esperado LA2612161430-07 ou o legado F07)" >&2; exit 2
fi
RAIZ="$(cd "$(dirname "$(readlink "$0" 2>/dev/null || echo "$0")")" && git rev-parse --show-toplevel)"
WS="$(dirname "$RAIZ")"
# shellcheck disable=SC1091
. "$RAIZ/docs/esteira/aceite.conf"
BRANCH_PRINCIPAL="${BRANCH_PRINCIPAL:-main}"
LOCKFILE="${LOCKFILE:-package-lock.json}"
DEPENDENCIAS_DIR="${DEPENDENCIAS_DIR:-node_modules}"
PREFIXO="$(basename "$RAIZ" | sed 's/-specs$//')"
PASTA="$WS/$PREFIXO-esteira-$F"
BRANCH="esteira/$F"
log() { echo "$@" >&2; }

# Link sem sobrescrever arquivo real
ligar() { # <alvo> <link>
  if [ -e "$2" ] && [ ! -L "$2" ]; then log "mantido (arquivo real): $2"; return 0; fi
  ln -sfn "$1" "$2"
}

links_em() { # <pasta>
  # Documentos ficam só no repositório de specs (<specs>/docs/); remove o link docs de versões antigas
  [ -L "$1/docs" ] && [ "$(readlink "$1/docs")" = "$RAIZ/docs" ] && rm "$1/docs"
  ligar "$RAIZ/.claude" "$1/.claude"
  ligar "$RAIZ/aceite.sh" "$1/aceite.sh"
  [ -f "$RAIZ/docs/esteira/workspace.md" ] && ligar "$RAIZ/docs/esteira/workspace.md" "$1/CLAUDE.md"
  return 0
}

# Deixa o checkout limpo sem perder nada: alterações vão para um stash nomeado
limpar() { # <repo> <motivo>
  if [ -n "$(git -C "$1" status --porcelain)" ]; then
    git -C "$1" stash push -u -m "esteira: $2" >&2 && log "stash em $(basename "$1"): esteira: $2"
  fi
}

instalar() { # <projeto no lugar da fatia> <projeto principal>
  local alvo="$1" principal="$2"
  [ -f "$alvo/package.json" ] || [ -f "$alvo/$LOCKFILE" ] || return 0
  if [ -d "$principal/$DEPENDENCIAS_DIR" ] && cmp -s "$alvo/$LOCKFILE" "$principal/$LOCKFILE"; then
    # Lockfile igual ao da principal: clonar as dependências (cópia sob demanda no APFS) é segundos, instalar é minutos
    if [ "$(uname)" = "Darwin" ] && cp -cR "$principal/$DEPENDENCIAS_DIR" "$alvo/$DEPENDENCIAS_DIR" 2>/dev/null; then
      log "dependências clonadas em $(basename "$alvo")"; return 0
    fi
  fi
  (cd "$alvo" && bash -c "$CMD_INSTALAR") >&2 2>&1 || log "aviso: $CMD_INSTALAR falhou em $(basename "$alvo")"
}

# Início da fatia: onde o branch saiu da principal. Numa nova tentativa que continua de um branch existente,
# é o ponto de partida original, não a ponta do branch (senão o aceite não vê o trabalho anterior).
inicio_de() { git -C "$1" merge-base "$BRANCH_PRINCIPAL" "$BRANCH" 2>/dev/null || git -C "$1" rev-parse HEAD; }

case "$ACAO" in
  links)
    links_em "$WS"
    echo "links criados em $WS"
    ;;

  criar)
    [ -n "$F" ] || { log "falta a fatia"; exit 2; }
    json="$(jq -nc --arg h "$(git -C "$RAIZ" rev-parse HEAD)" '{"'"$(basename "$RAIZ")"'": $h}')"
    if [ "$MODO" = "--isolada" ]; then
      mkdir -p "$PASTA"
      for P in $PROJETOS; do
        if [ ! -d "$PASTA/$P" ]; then
          git -C "$WS/$P" worktree add "$PASTA/$P" -b "$BRANCH" "$BRANCH_PRINCIPAL" >&2 2>&1 \
            || git -C "$WS/$P" worktree add "$PASTA/$P" "$BRANCH" >&2 2>&1 \
            || { log "falha ao criar worktree de $P"; exit 1; }
        fi
        json="$(jq -c --arg p "$P" --arg h "$(inicio_de "$WS/$P")" '. + {($p): $h}' <<< "$json")"
        instalar "$PASTA/$P" "$WS/$P"
      done
      for R in $(basename "$RAIZ") ${REFERENCIAS:-}; do ligar "$WS/$R" "$PASTA/$R"; done
      links_em "$PASTA"
      LUGAR="$PASTA"; ISOLADA=true
    else
      for P in $PROJETOS; do
        limpar "$WS/$P" "antes de $F"
        git -C "$WS/$P" checkout -q "$BRANCH_PRINCIPAL" >&2 || { log "falha ao voltar $P para $BRANCH_PRINCIPAL"; exit 1; }
        git -C "$WS/$P" checkout -q -b "$BRANCH" >&2 2>&1 || git -C "$WS/$P" checkout -q "$BRANCH" >&2 \
          || { log "falha ao criar branch em $P"; exit 1; }
        json="$(jq -c --arg p "$P" --arg h "$(inicio_de "$WS/$P")" '. + {($p): $h}' <<< "$json")"
      done
      links_em "$WS"
      LUGAR="$WS"; ISOLADA=false
    fi
    jq -nc --arg pasta "$LUGAR" --argjson isolada "$ISOLADA" --argjson c "$json" '{pasta: $pasta, isolada: $isolada, commit_inicio: $c}'
    ;;

  remover)
    [ -n "$F" ] || { log "falta a fatia"; exit 2; }
    for P in $PROJETOS; do
      REPO="$WS/$P"
      if [ -d "$PASTA/$P" ]; then
        limpar "$PASTA/$P" "sobra de $F"   # o stash é do repositório: fica visível no checkout principal
        git -C "$REPO" worktree remove --force "$PASTA/$P" >&2 2>&1
      elif [ "$(git -C "$REPO" branch --show-current)" = "$BRANCH" ]; then
        limpar "$REPO" "sobra de $F"
        git -C "$REPO" checkout -q "$BRANCH_PRINCIPAL" >&2
      fi
      git -C "$REPO" worktree prune >&2 2>&1
      [ "$MODO" = "--manter-branch" ] || git -C "$REPO" branch -D "$BRANCH" >&2 2>&1 || true
    done
    [ -d "$PASTA" ] && rm -rf "$PASTA"
    echo "removido $F"
    ;;

  *) log "ação desconhecida: $ACAO"; exit 2 ;;
esac
