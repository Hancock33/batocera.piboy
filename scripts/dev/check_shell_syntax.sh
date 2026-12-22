#!/bin/bash
# Parse every tracked shell script without running it, using the shell its
# shebang names. Exits 1 if any script has a syntax error.
set -uo pipefail

cd "$(dirname "$0")/../.." || exit 1

check() {
    local file first shell failed=0
    for file in "$@"; do
        [[ -L "$file" ]] && continue
        IFS= read -r first < "$file"
        case "$first" in
            '#!'*bash*)                         shell=bash ;;
            '#!'*/sh | '#!'*/sh\ * | '#!'*/ash) shell=dash ;;
            *)                                  continue ;;
        esac
        "$shell" -n "$file" || failed=1
    done
    return "$failed"
}
export -f check

# 1: no file has a shebang, anything higher: git grep itself failed
git grep -lIzE '^#!.*/(env )?(ba|a)?sh( |$)' -- ':!buildroot' ':!*.patch' > /dev/null || exit 1

if git grep -lIzE '^#!.*/(env )?(ba|a)?sh( |$)' -- ':!buildroot' ':!*.patch' \
    | xargs -0 -n 40 -P 4 bash -c 'check "$@"' _; then
    echo "Shell syntax OK"
else
    echo "Shell syntax errors found" >&2
    exit 1
fi
