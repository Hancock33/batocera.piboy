#!/bin/sh

BNAME=$1

FBOARD="${BNAME}.board"

if ! test -e "${FBOARD}"
then
    echo "file ${FBOARD} not found" >&2
    exit 1
fi

CONFDIR=$(dirname "${FBOARD}")
FDEFCONFIG="${BNAME}_defconfig"

# For untracked local changes
touch -a "${CONFDIR}/batocera-board.local.common"

# Print the lines of the files a file includes, the included files' own
# includes first, at any depth (a board may include another board).
expand_includes() {
    grep -E 'include ' "$1" | while read INC X
    do
        expand_includes "${CONFDIR}/${X}"
    done
    grep -E 'include ' "$1" | while read INC X
    do
        echo "# from file ${X}"
        grep -vE '^include ' "${CONFDIR}/${X}"
        echo
    done
}

expand_includes "${FBOARD}" > "${FDEFCONFIG}" || exit 1

echo "### from board file ###"   >> "${FDEFCONFIG}" || exit 1
grep -vE '^include ' "${FBOARD}" >> "${FDEFCONFIG}" || exit 1

exit 0
