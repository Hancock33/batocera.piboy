<!-- Header of the top-level README.md: edit scripts/misc/README.md and keep both the same. -->
![batocera.se logo](.github/header.png)

An unofficial build of [Batocera](https://batocera.org/), the retro-gaming
distribution, for the Experimental Pi
[PiBoy DMG and PiBoy XRS](https://web.archive.org/web/20240508141401/https://experimentalpi.com/PiBoy-DMG--Kit_p_18.html)
and for 64-bit PCs and handhelds such as the [Steam Deck](https://www.steamdeck.com/en/).

![batocera.piboy logo](.github/logo.jpg)

## Downloads

Development builds are updated periodically and are available from the
[download folder](https://mega.nz/folder/xgdhWJja#xw45B11mlTwkdLBAX7O4OQ).

| Image | For |
| --- | --- |
| `piboy4` | Raspberry Pi 4 in a PiBoy |
| `x86_64` | Steam Deck and other x86-64 PCs |

> **Note:** the `x86_64` build is compiled with
> `-O2 -march=x86-64-v3 -mtune=generic`, so it needs a processor that supports
> x86-64-v3 (AVX2). Most made since around **2015** do, but some low-end models
> do not.

## Logging in

Until you enable security, anyone on your network can log in over SSH or open
the network shares:

- **User:** `root`
- **Password:** `linux`

To replace it with a password of your own, set this in
`/userdata/system/batocera.conf` and restart:

```ini
system.security.enabled=1
```

A random password is created at the next start. EmulationStation shows it, and
`batocera-config setRootPassword <password>` changes it from the next restart.

> **Note:** this protects SSH and the main `share` folder. The other network
> shares, such as `roms` and `bios`, still allow guests, so only use the system
> on a network you trust. `system.samba.enabled=0` turns the shares off.

## What is different from Batocera

This fork adds and removes packages, and only supports the boards listed under
[Targets](#targets). [FORK.md](FORK.md) has the full list of differences.

- [PackageVersions.md](PackageVersions.md): every package, its version and when
  it was last updated
- [batocera-Changelog.md](batocera-Changelog.md): changes in each release

## Building

You need a Linux machine, plenty of free disk space and several hours for the
first build. [docker/Dockerfile](docker/Dockerfile) lists the packages to
install on Ubuntu.

1. Clone the repository with its Buildroot submodule:

   ```bash
   git clone --recurse-submodules https://github.com/Hancock33/batocera.piboy.git
   cd batocera.piboy
   ```

2. Configure an output directory for a target:

   ```bash
   ./build.sh "$HOME/build-dir/batocera.x86_64" x86_64
   ```

3. Build the image:

   ```bash
   make -C "$HOME/build-dir/batocera.x86_64"
   ```

The finished image is in `images/batocera/images/` inside the output directory.

To rebuild one package after changing it, then update the image:

```bash
make -C "$HOME/build-dir/batocera.x86_64" retroarch-dirclean retroarch
make -C "$HOME/build-dir/batocera.x86_64"
```

### Targets

| Target | Builds |
| --- | --- |
| `piboy4` | Image for a Raspberry Pi 4 in a PiBoy |
| `x86_64` | Image for the Steam Deck and other x86-64 PCs |
| `x86_64-lite` | Smaller `x86_64` image with only EmulationStation and RetroArch (FBNeo core) |
| `x86_wow64` | 32-bit libraries used by the `x86_64` image, not an image of its own |

You do not need to build `x86_wow64` first: the `x86_64` build downloads those
libraries ready-made.

## Repository layout

| Path | Contents |
| --- | --- |
| [`package/batocera`](package/batocera/README.md) | Emulators, ports, drivers and system packages |
| [`python-src`](python-src) | Emulator launchers and other Python code |
| [`board/batocera`](board/batocera) | Kernel configs, patches and files for each board |
| [`configs`](configs) | Build targets |
| [`scripts`](scripts) | Build, update and maintenance scripts |
| [`buildroot`](https://github.com/Hancock33/buildroot) | Buildroot fork, as a submodule |

Read [CODING-STYLE.md](CODING-STYLE.md) before changing a package.

## Credits and licence

All credit goes to the team at [batocera.org](https://batocera.org/).
See [LICENSE-NOTICE](LICENSE-NOTICE) for the licence.

Built with ![love](.github/love.png)
