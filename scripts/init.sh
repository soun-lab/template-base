#!/usr/bin/env bash
# Prepara um repositório criado a partir do template genérico: troca os marcadores (nome do
# repositório, título e descrição), define o dono do código e apaga o que só serve ao
# template (este script e o template.yml).
#
# Roda em Linux, macOS (bash 3.2) e Windows (Git Bash). Na raiz do repositório novo:
#   bash scripts/init.sh                       (pergunta cada valor)
#   bash scripts/init.sh --yes --repo meu-projeto --title "Meu Projeto" \
#     --description "Ferramenta que faz X." --codeowner @usuario
#
# OPT_* e SET_* são lidas por eval em ask().
# shellcheck disable=SC2034
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

MARKER_REPO='template-base'
MARKER_TITLE='Template Base'
MARKER_DESCRIPTION='Descrição do projeto em uma frase.'
TEMPLATE_ONLY='scripts/init.sh .github/workflows/template.yml'

fail() {
    printf '\n✖ %s\n' "$1" >&2
    exit 1
}

# Regras de cada valor: regex (ERE) e dica.
rule_regex() {
    case "$1" in
        repo) echo '^[A-Za-z0-9._-]+$' ;;
        title) echo '^[^[:space:]].{0,59}$' ;;
        description) echo '^[^[:space:]].{0,199}$' ;;
        codeowner) echo '^(@[A-Za-z0-9-]+(/[A-Za-z0-9_.-]+)?)?$' ;;
    esac
}
rule_hint() {
    case "$1" in
        repo) echo 'letras, números, ponto, hífen ou sublinhado' ;;
        title) echo 'até 60 caracteres' ;;
        description) echo 'uma frase, até 200 caracteres' ;;
        codeowner) echo '@usuario ou @org/time, ou vazio' ;;
    esac
}
valid() {
    printf '%s\n' "$2" | grep -Eq "$(rule_regex "$1")"
}

YES=0
OPT_repo='' OPT_title='' OPT_description='' OPT_codeowner=''
SET_repo=0 SET_title=0 SET_description=0 SET_codeowner=0
while [ $# -gt 0 ]; do
    case "$1" in
        -y | --yes) YES=1 ;;
        --repo | --title | --description | --codeowner)
            [ $# -ge 2 ] || fail "Falta o valor de $1."
            key="${1#--}"
            eval "OPT_$key=\$2; SET_$key=1"
            shift
            ;;
        *) fail "Opção desconhecida: $1" ;;
    esac
    shift
done

# ask <chave> <pergunta> <padrão>: valor da flag, o padrão com --yes, ou pergunta até ser válido.
ask() {
    local key="$1" label="$2" fallback="$3" given set answer
    eval "given=\$OPT_$key; set=\$SET_$key"
    if [ "$set" = 1 ]; then
        valid "$key" "$given" || fail "Valor inválido para --$key: \"$given\" ($(rule_hint "$key"))."
        printf '%s' "$given"
        return
    fi
    if [ "$YES" = 1 ]; then
        valid "$key" "$fallback" || fail "Valor padrão inválido para $key: \"$fallback\" ($(rule_hint "$key")). Informe --$key."
        printf '%s' "$fallback"
        return
    fi
    while true; do
        if [ -n "$fallback" ]; then printf '%s [%s]: ' "$label" "$fallback" >&2; else printf '%s: ' "$label" >&2; fi
        IFS= read -r answer || fail "Entrada terminou antes de todas as respostas."
        answer="$(printf '%s' "$answer" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
        [ -n "$answer" ] || answer="$fallback"
        if valid "$key" "$answer"; then
            printf '%s' "$answer"
            return
        fi
        printf '  Valor inválido (%s). Tente de novo.\n' "$(rule_hint "$key")" >&2
    done
}

# "meu-projeto_x" → "Meu Projeto X"
title_case() {
    printf '%s' "$1" | awk '{
        n = split($0, parts, /[-_.]+/); out = ""
        for (i = 1; i <= n; i++) if (parts[i] != "") {
            out = out (out == "" ? "" : " ") toupper(substr(parts[i], 1, 1)) substr(parts[i], 2)
        }
        print out
    }'
}

if ! grep -q '<!-- template:inicio -->' README.md 2>/dev/null; then
    fail "Não achei o bloco do template no README. O init já rodou?"
fi

printf 'Init do template genérico. Enter aceita o valor entre colchetes.\n\n' >&2

REPO="$(ask repo 'Nome do repositório' "$(basename "$ROOT")")"
TITLE="$(ask title 'Título do projeto (README)' "$(title_case "$REPO")")"
DESCRIPTION="$(ask description 'Descrição em uma frase' "$MARKER_DESCRIPTION")"
CODEOWNER="$(ask codeowner 'Dono do código no GitHub (@usuario ou @org/time; vazio = depois)' '')"

is_template_only() {
    case " $TEMPLATE_ONLY " in *" $1 "*) return 0 ;; esac
    return 1
}

# Troca literal (sem regex) dos marcadores em cada arquivo de texto; no README tira o bloco
# entre template:inicio e template:fim; no CODEOWNERS ativa a linha do dono.
export MARKER_REPO MARKER_TITLE MARKER_DESCRIPTION REPO TITLE DESCRIPTION CODEOWNER
changed=0
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
while IFS= read -r file; do
    rel="${file#./}"
    is_template_only "$rel" && continue
    grep -Iq . "$file" || continue # binário ou vazio
    awk -v readme="$([ "$rel" = README.md ] && echo 1 || echo 0)" \
        -v codeowners="$([ "$rel" = .github/CODEOWNERS ] && echo 1 || echo 0)" '
        function rep(s, a, b,    i, out) {
            out = ""
            while ((i = index(s, a)) > 0) { out = out substr(s, 1, i - 1) b; s = substr(s, i + length(a)) }
            return out s
        }
        readme && /<!-- template:inicio -->/ { skip = 1; next }
        readme && skip && /<!-- template:fim -->/ { skip = 0; eat = 1; next }
        skip { next }
        eat && /^[[:space:]]*$/ { next }
        { eat = 0 }
        codeowners && ENVIRON["CODEOWNER"] != "" && /^# \* @/ { print "* " ENVIRON["CODEOWNER"]; next }
        {
            line = rep($0, ENVIRON["MARKER_REPO"], ENVIRON["REPO"])
            line = rep(line, ENVIRON["MARKER_TITLE"], ENVIRON["TITLE"])
            line = rep(line, ENVIRON["MARKER_DESCRIPTION"], ENVIRON["DESCRIPTION"])
            print line
        }' "$file" >"$tmp"
    if ! cmp -s "$file" "$tmp"; then
        cat "$tmp" >"$file"
        changed=$((changed + 1))
    fi
done < <(find . \( -name .git -o -name node_modules \) -prune -o -type f -print)

for rel in $TEMPLATE_ONLY; do rm -f "$rel"; done
rmdir scripts 2>/dev/null || true

printf '\n✔ %s arquivos atualizados.\n' "$changed" >&2
printf '\nPróximos passos (detalhes no README):\n' >&2
printf '  1. Commit e push no main; depois crie o develop: git push origin main:develop\n' >&2
printf '  2. Ajuste o ci.yml (install, lint, test) quando o projeto tiver código.\n' >&2
printf '  3. Secrets, se houver: scripts/cadastrar-secrets.sh do soun-lab/.github.\n' >&2
