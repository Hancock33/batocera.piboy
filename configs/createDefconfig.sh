#!/bin/sh

# Two ways to call this script:
#   createDefconfig.sh <dir>/batocera-<target>                      (build.sh)
#   createDefconfig.sh <board file> <user defconfig> <output file>   (Makefile)
case $# in
    1)
        FBOARD="$1.board"
        FUSER=
        FDEFCONFIG="$1_defconfig"
        ;;
    3)
        FBOARD=$1
        FUSER=$2
        FDEFCONFIG=$3
        ;;
    *)
        echo "usage: $0 <dir>/batocera-<target>" >&2
        echo "       $0 <board file> <user defconfig> <output file>" >&2
        exit 1
        ;;
esac

if ! test -e "${FBOARD}"
then
    echo "file ${FBOARD} not found" >&2
    exit 1
fi

if test -n "${FUSER}" && ! test -e "${FUSER}"
then
    echo "file ${FUSER} not found" >&2
    exit 1
fi

CONFDIR=$(dirname "${FBOARD}")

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

# Options added with add-defconfig in batocera.mk; last, so they win
if test -n "${FUSER}"
then
    echo                             >> "${FDEFCONFIG}" || exit 1
    echo "### from add-defconfig ###" >> "${FDEFCONFIG}" || exit 1
    cat "${FUSER}"                   >> "${FDEFCONFIG}" || exit 1
fi

exit 0
