# This file is part of The Batocera Linux Distribution (https://batocera.org).
# Copyright (c) 2026 The Batocera Team.
#
# The Batocera Linux Distribution is free software: you can redistribute it
# and/or modify it under the terms of the GNU Lesser General Public License
# as published by the Free Software Foundation, either version 3 of the
# License, or (at your option) any later version.
#
# The Batocera Linux Distribution is distributed in the hope that it will be
# useful, but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU Lesser
# General Public License for more details.
#
# You should have received a copy of the GNU Lesser General Public License
# along with The Batocera Linux Distribution. If not, see
# <https://www.gnu.org/licenses/>.
#
# YOU MUST RETAIN THE LICENSE AND COPYRIGHT NOTICES ABOVE IN ANY
# REDISTRIBUTED VERSION OF THIS FILE.

from __future__ import annotations

import logging
import os
import shutil
from contextlib import AsyncExitStack, asynccontextmanager
from subprocess import CalledProcessError
from typing import TYPE_CHECKING, Final

from batocera_common.asyncio import run
from batocera_common.fs import MountFailedError, manage_mount, unmount
from batocera_common.paths import ROM_OVERLAY_DIR

from ..exceptions import BatoceraException

if TYPE_CHECKING:
    from _typeshed import StrPath
    from collections.abc import AsyncGenerator
    from pathlib import Path


_logger = logging.getLogger(__name__)

# The image is sparse, so this is its limit and not the space it takes up
_SAVE_IMAGE_NAME: Final = 'overlay.ext4'
_SAVE_IMAGE_SIZE: Final = 100 * 1024**2


async def _unmount_and_remove(mount_point: Path, /) -> None:
    if mount_point.is_mount():
        try:
            await unmount(mount_point)
        except Exception:
            _logger.exception("failed unmounting '%s'", mount_point)

            # Skip the follow-on removal if the umount failed because it might still
            # be connected to the ROM's save area (system crashing or bad state?).
            return

    shutil.rmtree(mount_point, ignore_errors=True)


def _escape_value(value: StrPath, /, *, include_colons: bool = False) -> str:
    """Escape a value for use in an overlayfs mount option string."""

    result = str(value).replace('\\', '\\\\').replace(',', r'\,')

    if include_colons:
        return result.replace(':', r'\:')

    return result


async def _create_save_image(image: Path, /) -> None:
    partial = image.with_name(f'{image.name}.part')

    try:
        with partial.open('wb') as f:
            f.truncate(_SAVE_IMAGE_SIZE)

        await run('mkfs.ext4', '-q', '-F', '-m', '0', '-J', 'size=4', partial, text=True, check=True)
        partial.replace(image)
    finally:
        partial.unlink(missing_ok=True)


@asynccontextmanager
async def _mount_save_image(image: Path, mount_point: Path, /) -> AsyncGenerator[Path]:
    """Mount an ext4 image to hold the saves of a filesystem that overlayfs can't write to (NTFS, etc.)."""

    if image.exists():
        # Repair after a power cut; a damaged image that can't be repaired then fails to mount
        await run('e2fsck', '-p', image, text=True, check=False)
    else:
        _logger.info("creating save image '%s'", image)
        await _create_save_image(image)

    mount_point.mkdir(parents=True, exist_ok=True)

    try:
        async with manage_mount(
            image, mount_point, type='ext4', options='loop,noatime', raise_on_unmount_failure=False
        ):
            yield mount_point
    finally:
        # rmdir, never rmtree: the saves must survive a failed unmount
        if not mount_point.is_mount() and mount_point.is_dir():
            mount_point.rmdir()


def _manage_overlay(lower_dir: Path, upper_dir: Path, work_dir: Path, mount_point: Path, /):
    components = ','.join(
        (
            f'lowerdir={_escape_value(lower_dir, include_colons=True)}',
            f'upperdir={_escape_value(upper_dir)}',
            f'workdir={_escape_value(work_dir)}',
        )
    )
    _logger.debug("mounting '%s' with components '%s'", mount_point, components)

    return manage_mount('overlay', mount_point, type='overlay', options=components, raise_on_unmount_failure=False)


@asynccontextmanager
async def mount_overlayfs(
    read_only_dir: Path, writable_dir: Path, /, *, required: bool = True, use_save_image: bool = False
) -> AsyncGenerator[Path]:
    """
    The Linux kernel's overlay file system (overlayfs) creates a virtual file
    system mount point based on a "stack" of two or more underlying directory
    trees where the lower directories get occluded (or overridden by)
    directories higher up the stack.

    Three things to note:

    - Changes are only written to the top-most directory or the 'upper'
      directory, in overlayfs jargon, while the 'lower' directories are
      effectively read-only.

    - Overlayfs operates at the logical file level as opposed to operating at
      the block-level, so it's perfectly fine (and normal) to mix file systems,
      such as a squashfs mount point being used as the read-only lower layer and
      some writable directory (coming from ext4 or even tmpfs) as the writable
      layer.

    - Overlayfs requires the writable directory be split into 'upper' and 'work'
      subdirectories. The 'work' directory is where in-flight changes accumulate
      before being atomically moved into the public 'upper' area. You'll see
      these "upper" and "work" sub-directories being created off the passed in
      "writable_dir" in the code below. This is a requirement of overlayfs and
      essentially internal workings. They must both exist on the same file
      system for the atomic moves to work properly.

    The main use-case in batocera will be supporting writes on top of a
    read-only underlying directory tree of files, specifically for emulators
    that take in a tree of files like DOS, Wine, Amiga, and probably others. To
    this end, this function takes in the read-only directory as well as the
    target writable directory, and returns the mount point of the overlay file
    system.

    Typically the read-only directory will be a ROM's squashfs mount point, and
    the writable directory will be the ROM's 'saves' path, while the returned
    mount-point will be /var/run/overlays/<...> (named after the ROM).

    This also means the user is free to manage their saved changes: they can
    delete them to reset the state of the game or they can back them up, etc.

    Some filesystems (NTFS, CIFS, etc.) can't hold the upper directory. With
    "use_save_image" the saves then go into an ext4 image in "writable_dir".
    """

    # If we were passed a single file, then overlay its parent directory
    maybe_rom_file = None
    if read_only_dir.is_file():
        _logger.debug("overlaying single-file or linked rom '%s'", read_only_dir)
        maybe_rom_file = read_only_dir.name
        read_only_dir = read_only_dir.parent

    # Where overlayfs keeps persistent writes
    writable_upper_dir = writable_dir / 'upper'
    writable_upper_dir.mkdir(parents=True, exist_ok=True)

    # Where overlayfs manages in-flight writes
    writable_work_dir = writable_dir / 'work'
    writable_work_dir.mkdir(parents=True, exist_ok=True)

    # Where overlayfs exposes the combined filesystem
    mount_point = ROM_OVERLAY_DIR / read_only_dir.name
    await _unmount_and_remove(mount_point)
    mount_point.mkdir(parents=True, exist_ok=True)

    save_image = writable_dir / _SAVE_IMAGE_NAME
    image_mount_point = ROM_OVERLAY_DIR / f'{read_only_dir.name}.image'

    # Left over from a launch that didn't clean up
    if image_mount_point.is_mount():
        await unmount(image_mount_point)

    try:
        async with AsyncExitStack() as mounts:
            overlay_dir = mount_point

            try:
                # An existing image holds the saves, so it has to be used from then on
                if use_save_image and save_image.exists():
                    raise MountFailedError(mount_point)

                await mounts.enter_async_context(
                    _manage_overlay(read_only_dir, writable_upper_dir, writable_work_dir, mount_point)
                )
            except MountFailedError:
                try:
                    if not use_save_image:
                        raise

                    is_new_image = not save_image.exists()
                    image_dir = await mounts.enter_async_context(_mount_save_image(save_image, image_mount_point))

                    image_upper_dir = image_dir / 'upper'
                    image_work_dir = image_dir / 'work'

                    if is_new_image:
                        # Bring over anything saved while the upper directory was usable
                        try:
                            shutil.copytree(writable_upper_dir, image_upper_dir, symlinks=True, dirs_exist_ok=True)
                        except OSError:
                            # A partial copy would hide the other saves on the next launch
                            save_image.unlink()
                            raise

                    image_upper_dir.mkdir(exist_ok=True)
                    image_work_dir.mkdir(exist_ok=True)

                    await mounts.enter_async_context(
                        _manage_overlay(read_only_dir, image_upper_dir, image_work_dir, mount_point)
                    )
                except (OSError, CalledProcessError) as e:
                    if required:
                        _logger.exception("failed mounting '%s'", mount_point)
                        raise BatoceraException(f"Unable to setup writable overlay for '{read_only_dir}'") from e

                    # Run off the read-only lower layer instead of failing the launch.
                    _logger.warning("failed mounting '%s': %s; continuing read-only", mount_point, e)
                    overlay_dir = read_only_dir

            yield (overlay_dir / maybe_rom_file) if maybe_rom_file else overlay_dir

    finally:
        _logger.debug("cleaning up '%s'", mount_point)

        if not mount_point.is_mount():
            shutil.rmtree(mount_point, ignore_errors=True)

        if save_image.exists():
            has_writes = True
        elif writable_upper_dir.is_dir():
            with os.scandir(writable_upper_dir) as entries:
                has_writes = bool(next(entries, None))
        else:
            has_writes = False

        _logger.debug("%s save directory '%s'", 'keeping populated' if has_writes else 'removing empty', writable_dir)

        if not has_writes:
            shutil.rmtree(writable_dir, ignore_errors=True)
