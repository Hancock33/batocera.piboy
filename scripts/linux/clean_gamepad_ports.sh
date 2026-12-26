#!/bin/bash
# Delete the build directories and the old evmapy .keys files of the ports that
# were changed to use the pad natively, and the launchers that changed with them.
#
# Usage: clean_gamepad_ports.sh <output directory>, such as output/x86_64

OUTPUT_DIR="$1"

if [ $# -ne 1 ] || [ ! -d "$OUTPUT_DIR/build" ]; then
    echo "Usage: $0 <output directory>, such as output/x86_64" >&2
    exit 1
fi

PACKAGES=(
    avp awgl bstone catacombgl dxx-rebirth ecwolf eduke32 hurrican iortcw nblood
    omf2097 openclaw openjk openjkdf2 openmohaa opentyrian2000 prototype
    raptorcots serioussam spacecadetpinball spacecadetpinball-hd srb2 tekwar
    theforceengine vcmi vkquake3
    batocera-launch batocera-launch-openjkdf2 batocera-launch-openmohaa
)

# .keys files that are not named after their package
KEYS=(catacomb etekwar ionfury mohaa opentyrian pcexhumed quake3 raptor rednukem rtcw)

# only versions, so that batocera-launch does not match batocera-launch-dolphin
VERSION_REGEX='^(custom|(v\.?|r|SRB2_release_)?[0-9].*|[0-9a-f]{40})$'

for package in "${PACKAGES[@]}"; do
    for path in "$OUTPUT_DIR/build/$package" "$OUTPUT_DIR/build/$package"-*; do
        version="${path#"$OUTPUT_DIR/build/$package"}"
        [ -d "$path" ] || continue
        [[ -z "$version" || "${version#-}" =~ $VERSION_REGEX ]] || continue
        echo "Deleting $path"
        rm -rf -- "$path"
    done
done

for name in "${PACKAGES[@]}" "${KEYS[@]}"; do
    path="$OUTPUT_DIR/target/usr/share/evmapy/$name.keys"
    [ -f "$path" ] || continue
    echo "Deleting $path"
    rm -f -- "$path"
done
