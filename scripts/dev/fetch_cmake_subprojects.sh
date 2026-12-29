#!/usr/bin/env bash
#
# Populate CMake FetchContent dependencies at the commits pinned in CMakeLists.txt.
#
# Usage: fetch_cmake_subprojects.sh <source-dir> <cache-dir> <name>...
#
# The repository and commit are read from the FetchContent_Declare(<name> ...) call
# in the sources, so a version bump needs no changes here. Archives are cached in
# <cache-dir> and extracted to <source-dir>/subprojects/<name>, which has to be
# given to CMake as FETCHCONTENT_SOURCE_DIR_<NAME>.

set -euo pipefail

if [ $# -lt 3 ]; then
	echo "usage: $0 <source-dir> <cache-dir> <name>..." >&2
	exit 1
fi

SRC_DIR=$1
CACHE_DIR=$2
shift 2

mkdir -p "${CACHE_DIR}"

# All CMakeLists.txt files that declare dependencies, without comments, on one line
DECLARATIONS=$(find "${SRC_DIR}" -name CMakeLists.txt -exec grep -liZ 'fetchcontent_declare' {} + \
	| xargs -0 sed 's/#.*//' | tr '\r\n\t' '   ')

# declare_get <name> <key>: print the value of a key in the declaration of a dependency
declare_get() {
	grep -oiE "fetchcontent_declare\( *$1 [^)]*\)" <<< "${DECLARATIONS}" \
		| grep -oE "$2 +[^ )]+" | head -n 1 | sed 's/.* //' || true
}

for name in "$@"; do
	url=$(declare_get "${name}" GIT_REPOSITORY)
	rev=$(declare_get "${name}" GIT_TAG)
	url=${url%.git}

	if [ -z "${url}" ] || [ -z "${rev}" ]; then
		echo "ERROR: ${name}: no FetchContent declaration with a git commit found" >&2
		exit 1
	fi
	if [[ "${url}" != https://github.com/* ]]; then
		echo "ERROR: ${name}: unsupported git host: ${url}" >&2
		exit 1
	fi

	archive="${CACHE_DIR}/${name}-${rev}.tar.gz"
	if [ ! -s "${archive}" ]; then
		echo ">>> subprojects: downloading ${url} ${rev}"
		curl -fsSL --retry 3 --connect-timeout 30 -o "${archive}.tmp" "${url}/archive/${rev}.tar.gz"
		mv "${archive}.tmp" "${archive}"
	fi

	rm -rf "${SRC_DIR}/subprojects/${name}"
	mkdir -p "${SRC_DIR}/subprojects/${name}"
	tar -xzf "${archive}" --strip-components=1 -C "${SRC_DIR}/subprojects/${name}"
done
