#!/bin/bash
# Lint every tracked Python script, including those without a .py extension.
# The rules are in pyproject.toml. Extra arguments are passed to ruff check.
#
#   scripts/dev/lint_python.sh
#   scripts/dev/lint_python.sh --fix
#   RUFF=/path/to/ruff scripts/dev/lint_python.sh    (default: uv run ruff)
set -euo pipefail

cd "$(dirname "$0")/../.."

if [[ -n "${RUFF:-}" ]]; then
    ruff=("$RUFF")
else
    ruff=(uv run ruff)
fi

mapfile -d '' -t files < <(git ls-files -z '*.py' '*.pyi')
count=${#files[@]}

# Scripts known only by their shebang, which must be on the first line
while IFS= read -r -d '' file; do
    [[ "$file" == *.py || "$file" == *.pyi || -L "$file" ]] && continue
    IFS= read -r first < "$file" || true
    [[ "$first" == '#!'*python* ]] && files+=("$file")
done < <(git grep -lIzE '^#!.*python' -- ':!buildroot' ':!*.patch')

if [[ "$count" -eq 0 ]]; then
    echo "No Python files found" >&2
    exit 1
fi

echo "Linting ${#files[@]} files, $((${#files[@]} - count)) of them without a .py extension"
printf '%s\0' "${files[@]}" | xargs -0 "${ruff[@]}" check --force-exclude "$@"
