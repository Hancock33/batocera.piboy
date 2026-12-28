#!/bin/bash
# Restore the executable bit on files that lost it when they were moved.
#
#   restore_exec_bits.sh          compare with HEAD (moves not committed yet)
#   restore_exec_bits.sh <ref>    compare with <ref>, a commit before the move
#
# Windows does not store the executable bit, so a moved file that is added again
# there becomes 100644. The mode is set in the git index, which works on Windows
# too. Nothing is committed. Only moved files are touched.

set -euo pipefail

cd "$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)"

BASE=$(git rev-parse --verify --quiet "${1:-HEAD}^{commit}") || {
	echo "error: unknown commit: ${1:-HEAD}" >&2
	exit 1
}

count=0
while IFS= read -r -d '' info && IFS= read -r -d '' _old && IFS= read -r -d '' new; do
	read -r old_mode new_mode _ <<< "${info#:}"
	[[ ${old_mode} == 100755 && ${new_mode} == 100644 ]] || continue
	git update-index --chmod=+x -- "${new}"
	if [[ -f ${new} ]]; then
		chmod +x -- "${new}"
	fi
	echo "+x ${new}"
	count=$((count + 1))
done < <(git diff --cached --raw -z -M -l0 --diff-filter=R "${BASE}")

echo "${count} file(s) restored"
if ((count)); then
	echo "Commit from this terminal with 'git commit' (no -a, no git add)."
fi
