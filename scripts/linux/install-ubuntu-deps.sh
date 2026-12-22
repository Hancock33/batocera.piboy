#!/bin/bash
# Install the packages needed to build without Docker on Ubuntu.
# Keep the list the same as docker/Dockerfile (gosu is only used there).
set -euo pipefail

if [[ "$(id -u)" -ne 0 ]]; then
    echo "This script must be run as root user." >&2
    exit 1
fi

ARCH="$(dpkg --print-architecture)"

PACKAGES=(
    bc
    bison
    build-essential
    ca-certificates
    cpio
    curl
    file
    flex
    gettext  # buildstats.sh
    git
    graphviz
    libcrypt-dev
    libncurses6
    libncurses-dev
    libssl-dev  # cmake build
    locales
    lzip
    mercurial
    mktorrent
    openjdk-17-jdk-headless  # use for kodi
    python3
    rsync
    subversion
    unzip
    wget
)

if [[ "$ARCH" == "amd64" ]]; then
    PACKAGES+=(
        gcc-multilib  # cross-compilation of 32-bit x86 builds on 64-bit host
        g++-multilib  # cross-compilation of 32-bit x86 builds on 64-bit host
        libc6:i386
        libncurses6:i386
        libstdc++6:i386
    )
    dpkg --add-architecture i386
else
    PACKAGES+=(
        gcc-mingw-w64-x86-64-win32  # wine
    )
fi

echo "Installing / updating ubuntu dependencies..."
apt-get update
apt-get install --no-install-recommends "${PACKAGES[@]}"

# The Docker image also changes these two defaults. They affect the whole
# system, so only say how to do it here.
if [[ "$(readlink -f /bin/sh)" == */dash ]]; then
    echo
    echo "Note: the Docker image uses bash as /bin/sh. To do the same, run:"
    echo "  echo 'dash dash/sh boolean false' | sudo debconf-set-selections"
    echo "  sudo DEBIAN_FRONTEND=noninteractive dpkg-reconfigure dash"
fi

if [[ -x /usr/bin/gnuinstall ]] && [[ "$(install --version)" != *"GNU coreutils"* ]]; then
    echo
    echo "Note: Buildroot rejects uutils install 0.8.0. To use GNU install, run:"
    echo "  sudo update-alternatives --install /usr/bin/install install /usr/bin/gnuinstall 100"
fi
