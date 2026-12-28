#!/usr/bin/env bash
# Structural checks for the CI/CD pipeline library.
# Runs locally (`bash scripts/check-library.sh`) and in CI
# (.github/workflows/validate.yml).
#
# Checks:
#   1. every folder contains a README.md
#   2. every pipeline/config file starts with a header comment block
#      naming FILE / WORKFLOW / USE CASE
#   3. no tab characters in any tracked text file
#   4. LF line endings only
#   5. every text file ends with a newline
set -euo pipefail

cd "$(dirname "$0")/.."

fail=0
note() { printf 'FAIL: %s\n' "$*"; fail=1; }

# ---------------------------------------------------------------- 1. READMEs
while IFS= read -r dir; do
  if ! find "$dir" -maxdepth 1 -iname 'README.md' -print -quit | grep -q .; then
    note "missing README.md in ${dir#./}"
  fi
done < <(find . -type d -not -path './.git*' -not -path './node_modules*' | sort)

# ------------------------------------------------------- 2. header comments
while IFS= read -r f; do
  first="$(grep -m1 -v '^[[:space:]]*$' "$f" || true)"
  case "$first" in
    '#'*|'//'*) ;;
    *) note "header comment block missing at top of ${f#./}"; continue ;;
  esac
  if ! head -n 12 "$f" | grep -qE '^[#/]+ *(FILE|WORKFLOW|USE CASE)'; then
    note "header block in ${f#./} does not name FILE / WORKFLOW / USE CASE"
  fi
done < <(find . -type f \( -name '*.yml' -o -name '*.groovy' -o -name 'Jenkinsfile*' \) \
  -not -path './.git/*' -not -path './.github/*' -not -path './node_modules/*' | sort)

# ------------------------------------------------------------- 3-5. hygiene
while IFS= read -r f; do
  if grep -qF "$(printf '\t')" "$f"; then
    note "tab character in ${f#./}"
  fi
  if grep -qF "$(printf '\r')" "$f"; then
    note "CRLF line ending in ${f#./}"
  fi
  if [ -n "$(tail -c1 "$f")" ]; then
    note "missing trailing newline in ${f#./}"
  fi
done < <(find . -type f \
  \( -name '*.md' -o -name '*.yml' -o -name '*.yaml' -o -name '*.groovy' \
     -o -name 'Jenkinsfile*' -o -name '*.sh' -o -name '*.py' -o -name '*.jsonc' \
     -o -name 'LICENSE' -o -name '.gitignore' -o -name '.gitattributes' \) \
  -not -path './.git/*' -not -path './node_modules/*' | sort)

if [ "$fail" -ne 0 ]; then
  echo "Library checks failed."
  exit 1
fi
echo "All library checks passed."
