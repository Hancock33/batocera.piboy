#!/bin/bash
set -e

# PWD = source dir
# BASE_DIR = build dir
# BUILD_DIR = base dir/build
# HOST_DIR = base dir/host
# BINARIES_DIR = images dir
# TARGET_DIR = target dir

# skip the group symbols (X86_ANY, RPI_GLES2...), which are set along with the target
BATOCERA_TARGET=$(sed -n -e '/_ANY=y$/d' -e '/_GLES[0-9]*=y$/d' -e '/_PLATFORM=y$/d' -e 's/^BR2_PACKAGE_BATOCERA_TARGET_\([A-Z_0-9]*\)=y$/\1/p' "${BR2_CONFIG}")
INITD="${TARGET_DIR}/etc/init.d"

# rename an init script to change its boot order, if it exists
move_initd() {
    if test -e "${INITD}/$1"
    then
        mv "${INITD}/$1" "${INITD}/$2"
    fi
}

# For the root user:
# 1. Use Bash instead of Dash for interactive use.
# 2. Set home directory to /userdata/system instead of /root.
sed -i "s|^root:x:.*$|root:x:0:0:root:/userdata/system:/bin/bash|g" "${TARGET_DIR}/etc/passwd"

rm -rf "${TARGET_DIR}/etc/dropbear"
ln -sfn "/userdata/system/.ssh" "${TARGET_DIR}/etc/dropbear"

# -n: on a rebuild, replace an existing link instead of following it
mkdir -p "${TARGET_DIR}/etc/emulationstation"
ln -sfn "/usr/share/emulationstation/es_systems.cfg" "${TARGET_DIR}/etc/emulationstation/es_systems.cfg"
ln -sfn "/usr/share/emulationstation/themes"         "${TARGET_DIR}/etc/emulationstation/themes"
mkdir -p "${TARGET_DIR}/usr/share/batocera/datainit/cheats"
ln -sfn "/userdata/cheats" "${TARGET_DIR}/usr/share/batocera/datainit/cheats/custom"

# make sure service scripts are executable
chmod 775 "${INITD}"/*
# pm-utils skips hooks that are not executable
chmod 755 "${TARGET_DIR}"/etc/pm/sleep.d/*
chmod 644 "${TARGET_DIR}"/usr/share/libretro/info/*.info

# init scripts we don't want:
#  S10triggerhappy, S40bluetoothd, S40xorg
#  S20urandom: we have custom urandom scripts
#  S50kodi:    we don't want the kodi startup script
#  S81cupsd:   we don't use cups / printing
for SCRIPT in S10triggerhappy S20urandom S40bluetoothd S40xorg S50kodi S81cupsd
do
    rm -f "${INITD}/${SCRIPT}"
done

rm -rf "${TARGET_DIR}/usr/share/cups"

# remove mono-api
rm -rf "${TARGET_DIR}/usr/lib/mono/lldb"
rm -rf "${TARGET_DIR}/usr/lib/tbb"
rm -rf "${TARGET_DIR}/usr/share/clc"

# use /userdata/system/iptables.conf for S35iptables
ln -sfn "/userdata/system/iptables.conf" "${TARGET_DIR}/etc/iptables.conf"

# aarch64 cython fix up
if test -e "${INITD}/S19piboy" || test "${BATOCERA_TARGET}" = "RPI4"
then
    find "${TARGET_DIR}/usr/lib" -iname "*-x86_64-linux-gnu.so" -exec rename 's/-x86_64-linux-gnu.so/-aarch64-linux-gnu.so/g' '{}' \;
fi

# only keep the emulationstation translations
find "${TARGET_DIR}/usr/share/locale" -type f -not -name 'emulationstation2.mo' -delete
find "${TARGET_DIR}/usr/share/locale" -xtype l -delete
find "${TARGET_DIR}/usr/share/locale" -empty -type d -delete

# we don't want default xorg files
rm -f "${TARGET_DIR}/etc/X11/xorg.conf"

# we want an empty boot directory (grub installation copies some files in the target boot directory)
rm -rf "${TARGET_DIR}/boot/grub"

# reorder the boot scripts for the network boot
move_initd S02acpid       S05acpid       # acpid requires /var/run, so it requires S03populate
move_initd S10udevd       S05udevd       # move to make number spaces
move_initd S30dbus-daemon S01dbus-daemon # move much earlier for the network (connman prerequisite) and pipewire
move_initd S40network     S07network     # move to make ifaces up sooner, mainly mountable/unmountable before/after share

# connman must start before share; drop the duplicate if S08connman is already there
if test -e "${INITD}/S08connman"
then
    rm -f "${INITD}/S45connman"
else
    move_initd S45connman S08connman
fi

if test -e "${INITD}/S21rngd"
then
    move_initd S21rngd S33rngd # move because it takes several seconds (on odroidgoa for example)
    # set rngd niceness to 10 (to decrease slowdown of other processes)
    sed -i "s/start-stop-daemon -S -q /start-stop-daemon -S -q -N 10 /g" "${INITD}/S33rngd"
fi

# remove kodi default joystick configuration files
# because, at a minimum, the file joystick.Sony.PLAYSTATION(R)3.Controller.xml makes references to PS4 controllers with axes which don't exist (making kodi crash)
# I prefer to put it here rather than in packages/kodi as there are already a lot of things
rm -f "${TARGET_DIR}/usr/share/kodi/system/keymaps/joystick."*.xml

# tmpfs or sysfs is mounted over these directories
# clearing these directories is required for the upgrade (otherwise, tar xf fails)
rm -rf "${TARGET_DIR}/"{var,run,sys,tmp}
mkdir "${TARGET_DIR}/"{var,run,sys,tmp}

# make /etc/shadow a file generated from /boot/batocera-boot.conf for security
touch "${TARGET_DIR}/run/batocera.shadow"
ln -sfn "../run/batocera.shadow" "${TARGET_DIR}/etc/shadow"

# fix pixbuf : Unable to load image-loading module: /lib/gdk-pixbuf-2.0/2.10.0/loaders/libpixbufloader-png.so
# this fix is to be removed once fixed. I've not found the exact source in buildroot. It prevents icons being displayed in filemanager and some others
if test "${BATOCERA_TARGET}" = "X86" || test "${BATOCERA_TARGET}" = "X86_64"
then
    ln -sfn "/usr/lib/gdk-pixbuf-2.0" "${TARGET_DIR}/lib/gdk-pixbuf-2.0"
fi

# timezone
# file generated from the output directory and compared to https://en.wikipedia.org/wiki/List_of_tz_database_time_zones
# because I don't know how to list them correctly
(cd "${TARGET_DIR}/usr/share/zoneinfo" && find . -type f | grep -vE '/right/|/posix/|\.tab|Factory' | sed 's|^\./||' | sort) > "${TARGET_DIR}/usr/share/batocera/tz"

# alsa lib
# on x86_64, pcsx2 has no sound because getgrnam_r returns successfully but the result parameter is not filled for an unknown reason (in alsa-lib)
AUDIOGROUP=$(grep -E "^audio:" "${TARGET_DIR}/etc/group" | cut -d : -f 3)
sed -i "s/defaults.pcm.ipc_gid .*$/defaults.pcm.ipc_gid ${AUDIOGROUP}/" "${TARGET_DIR}/usr/share/alsa/alsa.conf"

# bios file
mkdir -p "${TARGET_DIR}/usr/share/batocera/datainit/bios"
python "${BR2_EXTERNAL_BATOCERA_PATH}/package/batocera/core/batocera-scripts/scripts/batocera-systems" --createReadme > "${TARGET_DIR}/usr/share/batocera/datainit/bios/readme.txt"

# enable serial console
SYSTEM_GETTY_PORT=$(sed -n 's/^BR2_TARGET_GENERIC_GETTY_PORT="\(.*\)"$/\1/p' "${BR2_CONFIG}")
if test -n "${SYSTEM_GETTY_PORT}"
then
    SYSTEM_GETTY_BAUDRATE=$(sed -n 's/^BR2_TARGET_GENERIC_GETTY_BAUDRATE_\([0-9]*\)=y$/\1/p' "${BR2_CONFIG}")
    sed -i -e '/# GENERIC_SERIAL$/s~^.*#~S0::respawn:/sbin/getty -n -L -l /usr/bin/batocera-autologin '"${SYSTEM_GETTY_PORT} ${SYSTEM_GETTY_BAUDRATE}"' vt100 #~' \
        "${TARGET_DIR}/etc/inittab"
fi

# empty the Adwaita cursors directory
rm -rf "${TARGET_DIR}/usr/share/icons/Adwaita/cursors"
mkdir -p "${TARGET_DIR}/usr/share/icons/Adwaita/cursors"

# remove documentation and examples
rm -rf \
    "${TARGET_DIR}/usr/bin/mame/docs" \
    "${TARGET_DIR}/usr/bin/mame/ini/examples" \
    "${TARGET_DIR}/usr/bin/pcsx2/resources/docs" \
    "${TARGET_DIR}/usr/lib/python3."*/site-packages/numpy/doc \
    "${TARGET_DIR}/usr/lib/python3."*/site-packages/numpy/_core/tests/examples \
    "${TARGET_DIR}/usr/libexec/lzo/examples" \
    "${TARGET_DIR}/usr/share/batocera/shaders/bezel/Mega_Bezel/resource/docs" \
    "${TARGET_DIR}/usr/share/batocera/shaders/docs" \
    "${TARGET_DIR}/usr/share/examples" \
    "${TARGET_DIR}/usr/share/kde4" \
    "${TARGET_DIR}/usr/share/ledspicer/doc" \
    "${TARGET_DIR}/usr/share/lirc/python-pkg/lirc/doc" \
    "${TARGET_DIR}/usr/share/mc/examples" \
    "${TARGET_DIR}/usr/share/qt6/doc" \
    "${TARGET_DIR}/usr/share/vpl" \
    "${TARGET_DIR}/usr/wine/wine-custom/share/man" \
    "${TARGET_DIR}/usr/wine/wine-proton/share/man"

# remove the libvpl environment script and qmake module files, only used for building
rm -rf \
    "${TARGET_DIR}/usr/etc/vpl" \
    "${TARGET_DIR}/usr/mkspecs"
rmdir "${TARGET_DIR}/usr/etc" 2>/dev/null || true

# remove the qt6 qmake and metatype files, only used for building
rm -rf \
    "${TARGET_DIR}/usr/lib/qt6/metatypes" \
    "${TARGET_DIR}/usr/lib/qt6/mkspecs"

# remove the mariadb tools, kodi only needs the client library
rm -f \
    "${TARGET_DIR}/usr/bin/"{mariadb,mysql}* \
    "${TARGET_DIR}/usr/bin/"{msql2mysql,my_print_defaults,replace}

# remove the vulkan validation layer and registry, only used for debugging and building
rm -rf \
    "${TARGET_DIR}/usr/lib/libVkLayer_khronos_validation.so" \
    "${TARGET_DIR}/usr/share/vulkan/explicit_layer.d/VkLayer_khronos_validation.json" \
    "${TARGET_DIR}/usr/share/vulkan/registry"

# remove build logs and static libraries
find "${TARGET_DIR}/usr" -type f \( -name ".applied_patches_list" -o -name ".stamp_*" -o -name "*.a" \) -delete

# remove changelogs, readmes, licences and file lists
find "${TARGET_DIR}" -type f \( -name "CHANGELOG*" -o -name "changelog.txt" -o -name "README*" \
    -o -name "LICENSE*" -o -name "license*" -o -name ".files-list*.before" \) -delete

## split target dir into 2 because of the 4GB image size limit
# in initrd, the 2 targets will be mounted as one

# generate image 2
echo "Generating ${BINARIES_DIR}/rufomaculata..."
set -o pipefail
# BATOCERA_RUFOMACULATA_DIRS comes from external.mk; unquoted to split into one argument per directory
tar -C "${TARGET_DIR}" --ignore-failed-read -c ${BATOCERA_RUFOMACULATA_DIRS:?} \
    | "${HOST_DIR}/bin/mksquashfs" - "${BINARIES_DIR}/rufomaculata" -tar -noappend -b 128K -comp zstd

# With PARALLEL_BUILD it is difficult to control which of two
# conflicting files from different packages will be the one ending up
# in the final image.  We take any files written to a special
# directory ${BINARIES_DIR}/batocera-target/ and overwrite those
# in the main target tree.

if [ -d "${BINARIES_DIR}/batocera-target" ]; then
    cp -pr "${BINARIES_DIR}/batocera-target/./" "${TARGET_DIR}/./"
fi
