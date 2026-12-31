#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"

usage() {
    echo 'Save the host packages of a build as an SDK, so that a clean build of'
    echo 'the same target can reuse them instead of building them again.'
    echo
    echo 'This script requires three arguments:'
    echo 'the action, the output directory and the target.'
    echo 'For example...'
    echo
    echo "  $0 save \$HOME/batocera.piboy4 piboy4"
    echo "  $0 restore \$HOME/batocera.piboy4 piboy4"
    echo
    echo 'save finishes the build in the output directory, then saves its SDK.'
    echo 'restore configures a new or cleaned output directory and adds the SDK.'
    echo 'Run make in the output directory after it.'
    echo
    echo 'More arguments are given to make, for example -j8.'
    echo 'SDKs go to $HOME/sdk, set SDK_DIR to use another directory.'
}

if [[ $# -lt 3 ]]; then
    usage
    exit 1
fi

ACTION="$1"
OUTPUT="$2"
TARGET="$3"
shift 3

if [[ ! -f "$ROOT/configs/batocera-$TARGET.board" ]]; then
    echo "Unknown target: $TARGET" >&2
    echo "Run '$ROOT/build.sh list-targets' to see the available targets." >&2
    exit 1
fi

SDK_DIR="${SDK_DIR:-$HOME/sdk}"
mkdir -p "$SDK_DIR"
SDK="$(cd "$SDK_DIR" && pwd)/$TARGET.tar.gz"

save() {
    if [[ ! -f "$OUTPUT/.config" ]]; then
        echo "$OUTPUT is not configured, run build.sh first" >&2
        exit 1
    fi

    make -C "$OUTPUT" "$@" sdk BR2_SDK_PREFIX="$TARGET-sdk"
    # make clean removes the images directory, so do not leave the SDK there
    mv -f "$OUTPUT/images/$TARGET-sdk.tar.gz" "$SDK"
    echo "SDK saved to $SDK"
}

restore() {
    if [[ ! -f "$SDK" ]]; then
        echo "$SDK not found, run '$0 save' first" >&2
        exit 1
    fi
    if [[ -e "$OUTPUT/host" || -e "$OUTPUT/per-package" ]]; then
        echo "$OUTPUT is already built, run make clean there first" >&2
        exit 1
    fi

    "$ROOT/build.sh" "$OUTPUT" "$TARGET"
    mkdir -p "$OUTPUT/host"
    tar xf "$SDK" --strip-components=1 -C "$OUTPUT/host"
    "$OUTPUT/host/relocate-sdk.sh"
    make -C "$OUTPUT" "$@" restore-sdk-stamps
    echo "SDK restored, run make in $OUTPUT to build"
}

case "$ACTION" in
    save|restore) "$ACTION" "$@" ;;
    *) usage; exit 1 ;;
esac
