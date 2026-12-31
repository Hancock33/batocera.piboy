#!/bin/bash -e

# post image script for piboy3, piboy4 and x86_64

# PWD = source dir
# BASE_DIR = build dir
# BUILD_DIR = base dir/build
# HOST_DIR = base dir/host
# BINARIES_DIR = images dir
# TARGET_DIR = target dir

##### find the board ###########
br2_enabled() {
    grep -qE "^$1=y$" "${BR2_CONFIG}"
}

if br2_enabled BR2_PACKAGE_BATOCERA_TARGET_X86_64
then
    BOARD=x86_64
    BOARD_PATH=x86
elif br2_enabled BR2_PACKAGE_XPI_GAMECON_RPI && br2_enabled BR2_PACKAGE_BATOCERA_TARGET_BCM2711
then
    BOARD=piboy4
    BOARD_PATH=broadcom/piboy4
elif br2_enabled BR2_PACKAGE_XPI_GAMECON_RPI && br2_enabled BR2_PACKAGE_BATOCERA_TARGET_BCM2837
then
    BOARD=piboy3
    BOARD_PATH=broadcom/piboy3
else
    echo "$0: unsupported target, expected piboy3, piboy4 or x86_64" >&2
    exit 1
fi

##### constants ################
BOARD_DIR="${BR2_EXTERNAL_BATOCERA_PATH}/board/batocera/${BOARD_PATH}"
BATOCERA_BINARIES_DIR="${BINARIES_DIR}/batocera"
BOOT_DIR="${BATOCERA_BINARIES_DIR}/boot"
IMAGES_DIR="${BATOCERA_BINARIES_DIR}/images/${BOARD}"
GENIMAGE_TMP="${BUILD_DIR}/genimage.tmp"
GENIMAGE_ROOT="${BUILD_DIR}/genimage.root"
VERSION_FILE="${TARGET_DIR}/usr/share/batocera/batocera.version"
SMB_DIR=/mnt/smb

SUFFIXVERSION=$(sed -e 's/^\([0-9.]*\).*$/\1/' "${VERSION_FILE}") # xx.yy version
SUFFIXDATE=$(date +%Y%m%d)
BOOT_TAR="${IMAGES_DIR}/boot-${BOARD}-${SUFFIXVERSION}-${SUFFIXDATE}.tar.xz"
IMG="${IMAGES_DIR}/batocera-${BOARD}-${SUFFIXVERSION}-${SUFFIXDATE}.img"
################################

# $1 = genimage config file name in BOARD_DIR
run_genimage() {
    sed -e s+'@files'+"${FILES}"+ "${BOARD_DIR}/$1" | tr '@' '\n' > "${BATOCERA_BINARIES_DIR}/$1"
    # remove the genimage temp path as sometimes genimage fails to start
    rm -rf "${GENIMAGE_TMP}"
    "${HOST_DIR}/bin/genimage" --rootpath="${GENIMAGE_ROOT}" --inputpath="${BOOT_DIR}" --outputpath="${BATOCERA_BINARIES_DIR}" --config="${BATOCERA_BINARIES_DIR}/$1" --tmppath="${GENIMAGE_TMP}"
    rm -rf "${GENIMAGE_TMP}"
}

#### clean the (previous if exists) target directory ###
rm -rf "${BATOCERA_BINARIES_DIR}"
mkdir -p "${IMAGES_DIR}"

#### prepare the boot dir ######
bash "${BOARD_DIR}/create-boot-script.sh" "${HOST_DIR}" "${BOARD_DIR}" "${BUILD_DIR}" "${BINARIES_DIR}" "${TARGET_DIR}" "${BATOCERA_BINARIES_DIR}"
# add some common files
cp -pr "${BINARIES_DIR}/tools"              "${BOOT_DIR}/"
cp     "${BINARIES_DIR}/batocera-boot.conf" "${BOOT_DIR}/"
echo   "${BOARD}" > "${BOOT_DIR}/boot/batocera.board"

#### boot.tar.xz ###############
# must be created before the .update files are renamed below
echo "creating ${BOOT_TAR}"
(cd "${BOOT_DIR}" && XZ_DEFAULTS="-1 -T$(nproc) -v" tar -cJf "${BOOT_TAR}" *)

# rename the squashfs : the .update is the version that will be renamed at boot to replace the old version
mv "${BOOT_DIR}/boot/batocera.update"     "${BOOT_DIR}/boot/batocera"
mv "${BOOT_DIR}/boot/rufomaculata.update" "${BOOT_DIR}/boot/rufomaculata"

#### *.img #####################
echo "creating ${IMG}.xz" >&2
FILES=$(find "${BOOT_DIR}" -type f | sed -e s+"^${BOOT_DIR}/\(.*\)$"+"file \1 \{ image = '\1' }"+ | tr '\n' '@')

# genimage copies its whole rootpath on each run, but the images only use
# /userdata from it, so don't give it the full target directory
rm -rf "${GENIMAGE_ROOT}"
mkdir -p "${GENIMAGE_ROOT}"
cp -a "${TARGET_DIR}/userdata" "${GENIMAGE_ROOT}/"

# syslinux boards build boot.vfat first so the bootloader can be installed in it
if br2_enabled BR2_TARGET_SYSLINUX
then
    echo "installing syslinux" >&2
    run_genimage genimage-boot.cfg
    "${HOST_DIR}/bin/syslinux" -i "${BATOCERA_BINARIES_DIR}/boot.vfat" -d "/boot/syslinux"
fi
run_genimage genimage.cfg
rm -rf "${GENIMAGE_ROOT}"

rm -f "${BATOCERA_BINARIES_DIR}/boot.vfat" "${BATOCERA_BINARIES_DIR}/userdata.ext4"
mv "${BATOCERA_BINARIES_DIR}/batocera.img" "${IMG}"
xz -T"$(nproc)" -1 -v "${IMG}"

# rename the boot to boot_arch
mv "${BOOT_DIR}" "${BATOCERA_BINARIES_DIR}/boot_${BOARD}"

# copy the version file needed for version check
cp "${VERSION_FILE}" "${IMAGES_DIR}/"

#### sha256 ####################
# hash both files at once, then write SHA256SUMS in a fixed order
PIDS=()
for FILE in "${BOOT_TAR}" "${IMG}.xz"
do
    echo "creating ${FILE}.sha256"
    (set -o pipefail; sha256sum "${FILE}" | cut -d ' ' -f 1 > "${FILE}.sha256") &
    PIDS+=($!)
done
# wait on each one so that a failure stops the script
for PID in "${PIDS[@]}"
do
    wait "${PID}"
done

for FILE in "${BOOT_TAR}" "${IMG}.xz"
do
    CKS=$(cat "${FILE}.sha256")
    echo "${CKS}  $(basename "${FILE}")" >> "${BATOCERA_BINARIES_DIR}/SHA256SUMS"
done

#### update the target dir with some information files
# without this check an unmounted share is silently filled on the local disk
# SMB_DIR may be a symlink to a folder inside the share, so look for the mount holding it
SMB_MOUNT=$(findmnt -n -o TARGET -T "${SMB_DIR}" || true)
if [ -z "${SMB_MOUNT}" ] || [ "${SMB_MOUNT}" = "/" ]
then
    echo "${SMB_DIR} is not mounted, images left in ${BATOCERA_BINARIES_DIR}/images" >&2
    exit 1
fi
rsync -ah --progress "${BATOCERA_BINARIES_DIR}/images/" "${SMB_DIR}"
