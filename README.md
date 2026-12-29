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

## Packages Changelog

**Package Type**|**Package**|**Version**|**Last Update**
-----|:-----:|:-----:|:-----:
Boot|[batocera-rkbin](http://github.com/batocera-linux/batocera-rkbin)|7329785bb646dfbeffbf4f4964182aedda5de523|Dec 29, 2026
Emulationstation|[batocera-emulationstation](http://github.com/batocera-linux/batocera-emulationstation)|726c0431c93a4157e1a9541b7c9b725fdd937b86|Dec 29, 2026
Emulators|[duckstation](http://github.com/stenzek/duckstation)|cd07dfb12f76de5ffb3d6f8f4b7f1a4adea7badb|Dec 29, 2026
Emulators|[duckstation-patches](http://github.com/duckstation/chtdb)|9d0629204cf34f37468bc0cd4add8902c5801bbc|Dec 29, 2026
Emulators|[eden](https://git.eden-emu.dev/eden-emu/eden)|276b9eff703cb03192d2f8a6076aab7a4dec516f|Dec 29, 2026
Emulators|[xenia-edge](https://github.com/has207/xenia-edge.git)|06f3bc3f4d6bd83c354eef93d6150821ca834a21|Dec 29, 2026
Ports|[fallout2-ce](http://github.com/fallout2-ce/fallout2-ce)|12eeb4f5148a0c0c5df0244f48b84df12f5eba42|Dec 29, 2026
Streaming|[moonlight-qt](https://github.com/moonlight-stream/moonlight-qt)|814b60ba7fa32b7cffbc2f17f1372f0360f672cc|Dec 29, 2026
Controllers|[xone](http://github.com/dlundqvist/xone)|071ad3ef7eb1a8c1a59bb4690c1d56c2e6381f89|Dec 29, 2026
Emulators|[libretro-core-info](http://github.com/libretro/libretro-super)|8fb16ee3761f479c9357b83c773a84579eb31888|Dec 29, 2026
Emulators|[retroarch](http://github.com/libretro/RetroArch)|789b196f755fd89ebae1c128a5c4f561a7a7fb8f|Dec 29, 2026
Engines|[libpinmame](http://github.com/vpinball/pinmame)|9821572f6c1ece729ca10cd6b4c981e482e5cfbb|Dec 29, 2026
Engines|[vpinball](http://github.com/vpinball/vpinball)|3c0fa80d6952054a22aef764a354249d582b07c3|Dec 29, 2026
Ports|[doomretro](http://github.com/bradharding/doomretro)|6592c98bac6e84bbd37bdddb0e9fa7cadf3c0356|Dec 29, 2026
Emulators|[libretro-beetle-psx](http://github.com/libretro/beetle-psx-libretro)|1f313ad6c72f971ce76676c34e273a29b5d74443|Dec 29, 2026
Emulators|[libretro-boom3](http://github.com/libretro/boom3)|ba3fedd8a766f1fef8637c22066b7d42279172cd|Dec 29, 2026
Emulators|[libretro-fbneo](http://github.com/libretro/FBNeo)|c80a9ca5fec60d8928012ed05bed22f62aafeb9f|Dec 29, 2026
Emulators|[libretro-fceumm](http://github.com/libretro/libretro-fceumm)|261ae5db3be626f39c8ff355cce333ac91e9a9d3|Dec 29, 2026
Emulators|[libretro-hyperscanemu](http://github.com/AloysHF/HyperScanEmu)|36c18c5e6fe45778b83f9188e9de85543011cfa4|Dec 29, 2026
Emulators|[libretro-mgba](http://github.com/mgba-emu/mgba)|b01b4455babc57f8c7f425783ac149e97eec1dd1|Dec 29, 2026
Emulators|[libretro-parallel-dc](http://github.com/libretro/parallel-dc)|5695678b0cff81e62d272eee8d9e8c36645c08e1|Dec 29, 2026
Emulators|[libretro-parallel-gx1](http://github.com/libretro/parallel-gx1)|2d055fdfe7c85e70d9459ae5071003067088d1f5|Dec 29, 2026
Emulators|[libretro-parallel-n64](http://github.com/libretro/parallel-n64)|3c5da52a6b205e2e82cc0a2f5b7542c809b20e43|Dec 29, 2026
Emulators|[libretro-prboom](http://github.com/libretro/libretro-prboom)|574b2352f83cd9158719c5ce8e0baac2304c6990|Dec 29, 2026
Emulators|[libretro-puae](http://github.com/sonninnos/libretro-uae)|5f08f5b3f54f30417d88485f37a9bccb2cb2201c|Dec 29, 2026
Emulators|[libretro-puae2021](http://github.com/sonninnos/libretro-uae)|7a985e9314a97a27b300c87f5b609ccca14a8785|Dec 29, 2026
Emulators|[libretro-quicknes](http://github.com/libretro/QuickNES_Core)|19249b49fc7432598faad0989ee2fd4d5df6b257|Dec 29, 2026
Emulators|[libretro-snes9x-next](http://github.com/libretro/snes9x2010)|2c265f9924173bf486602a67c1d4f25ff689cb85|Dec 29, 2026
Emulators|[libretro-supermodel](http://github.com/libretro/Libretro-Supermodel)|e2123bdf2d9864b8b1786d33e61a13b85b8d46bc|Dec 29, 2026
Emulators|[libretro-theodore](https://github.com/Zlika/theodore.git)|21f5850f897e41c5de2043dc1c7e4e39101e2461|Dec 29, 2026
Emulators|[libretro-tyrquake](http://github.com/libretro/tyrquake)|86aeac46b355019ae34da77158d748b99e6cfafb|Dec 29, 2026
Emulators|[libretro-vba-m](https://github.com/visualboyadvance-m/visualboyadvance-m)|6f8c3731b56c2882e963cef5edf53c5e26c969a7|Dec 29, 2026
Emulators|[libretro-vitaquake2](http://github.com/libretro/vitaquake2)|ac0e79a2e4a067f6f4b1b41c3b9632cfc772724f|Dec 29, 2026
Emulators|[libretro-vitaquake3](http://github.com/libretro/vitaquake3)|2fdd74ecda1add9aff8f2820ac7acf81e3c6bdb3|Dec 29, 2026
Emulators|[slang-shaders](http://github.com/libretro/slang-shaders)|4020ae98fbfe32e0e45938a65efa232d89bf7d03|Dec 29, 2026
Emulators|[applewin](https://github.com/audetto/AppleWin.git)|70cad20b2f603785f7871cf5dc14559a68097f36|Dec 28, 2026
Emulators|[armsx2](https://github.com/ARMSX2/ARMSX2.git)|nightly-20261228|Dec 28, 2026
Emulators|[dolphin-emu](https://github.com/dolphin-emu/dolphin)|35ac3a3a4245b32ac52cca60a8d33a63e73018ac|Dec 28, 2026
Emulators|[keisho](https://github.com/Keisho-Emu/Keisho.git)|v0.9.66|Dec 28, 2026
Emulators|[pcsx2](http://github.com/pcsx2/pcsx2)|v2.9.271|Dec 28, 2026
Emulators|[rpcs3](https://github.com/RPCS3/rpcs3.git)|f39f667171d8d7b75b632df7bba0dd644ed5ad7b|Dec 28, 2026
Emulators|[touchhle](https://github.com/touchHLE/touchHLE.git)|e0aceb922c0bf820c064b21b365aa56584646f4e|Dec 28, 2026
Emulators|[vita3k](https://github.com/vita3k/vita3k)|e6650148d2bac33c948bdac43c56f81060276cad|Dec 28, 2026
Emulators|[xbased](http://github.com/crazyriddler/xbased)|v1.4.10|Dec 28, 2026
Firmwares|[firmware-radxa](http://github.com/radxa-pkg/radxa-firmware)|0.2.45|Dec 28, 2026
Hardware|[pironman5](http://github.com/sunfounder/pironman5)|v1.4.4|Dec 28, 2026
Libraries|[pm_auto](http://github.com/sunfounder/pm_auto)|2.0.10|Dec 28, 2026
Ports|[jazz2-native](http://github.com/deathkiller/jazz2-native)|1544138f874e473b1c7ebe568cb6992b05d5dd2d|Dec 28, 2026
Utils|[switchres](http://github.com/antonioginer/switchres)|v2.2.3|Dec 28, 2026
Wine|[wine-x86](https://github.com/Hancock33/batocera-32bit-libs/releases)|20261228|Dec 28, 2026
Controllers|[xpad-noone](http://github.com/forkymcforkface/xpad-noone)|89e50526fa1f3e4350388bbf1aa3f3a8c26099b4|Dec 28, 2026
Ports|[yquake2](http://github.com/yquake2/yquake2remaster)|68150cd4ed4232d9c9f4f59d0bf8e0882036ff33|Dec 28, 2026
Ports|[sonic2013](http://github.com/RSDKModding/RSDKv4-Decompilation)|2abc06cb3bef32c77a7cacdb4e9ebb3a59459401|Dec 28, 2026
Ports|[soniccd](http://github.com/RSDKModding/RSDKv3-Decompilation)|2fb3457e4e53abd53a9efb0b37e7d57de1fd0623|Dec 28, 2026
Emulators|[libretro-armsx2](https://github.com/ARMSX2/ARMSX2.git)|nightly-20261228|Dec 28, 2026
Emulators|[libretro-atari800](http://github.com/libretro/libretro-atari800)|976efff635e8b9f5503e340964181321d4dba578|Dec 28, 2026
Emulators|[libretro-bsnes](http://github.com/libretro/bsnes-libretro)|8bed8ea19c7b052daba8dd78cb456d29a4718988|Dec 28, 2026
Emulators|[libretro-bsnes-jg](http://github.com/libretro/bsnes-jg)|83d5d097490cfc16be7d4d9025d62bdcf6a652a4|Dec 28, 2026
Emulators|[libretro-gearboy](http://github.com/drhelius/Gearboy)|cb251628146d40d4c493c61ef8ad21dd9826ddda|Dec 28, 2026
Emulators|[libretro-gearcoleco](http://github.com/drhelius/Gearcoleco)|254e5a8d57142dec50d25477b4a4e525e413045d|Dec 28, 2026
Emulators|[libretro-geargrafx](http://github.com/drhelius/Geargrafx)|8b844afbae2326227884fe71e297b93e661d9312|Dec 28, 2026
Emulators|[libretro-gearlynx](http://github.com/drhelius/Gearlynx)|5a916ce51ddbf42b0b4da099e18ac34165ef2fdd|Dec 28, 2026
Emulators|[libretro-gearsystem](http://github.com/drhelius/Gearsystem)|5df4bb34d4ff665960cc7a824ec2de55c13089ee|Dec 28, 2026
Emulators|[libretro-gpsp](http://github.com/libretro/gpsp)|e887ade1761fbd7622ad0f41e7966741b8e7e8ba|Dec 28, 2026
Emulators|[libretro-mame2003-plus](http://github.com/libretro/mame2003-plus-libretro)|d8f78d701e03bb2b9bf04d19557afe12ac916a3e|Dec 28, 2026
Emulators|[libretro-stella](http://github.com/stella-emu/stella)|704b63a3ed3bec2d9a583fe9ba84be8ce9f465f0|Dec 28, 2026
Emulators|[libretro-vice](http://github.com/sonninnos/libretro-vice)|824cf3bf41f6c56c2e98a61d2a0f9c5d31e17a07|Dec 28, 2026
Emulators|[libretro-virtualjaguar](http://github.com/libretro/virtualjaguar-libretro)|v3.17.0|Dec 28, 2026
Ports|[yquake2-rogue](http://github.com/yquake2/rogue)|26c831c56e9954169e3b98e98cce33f34159430f|Dec 28, 2026
Ports|[yquake2-xatrix](http://github.com/yquake2/xatrix)|1c33e3ae9970ccb40dddc1c127c740fd43c100b9|Dec 28, 2026
Ports|[yquake2-zaero](http://github.com/yquake2/zaero)|a3448a5758e3076ef4c0eefb04dc463bbf96a923|Dec 28, 2026
Emulators|[amiberry](http://github.com/BlitterStudio/amiberry)|v8.6.1|Dec 27, 2026
Emulators|[eka2l1](https://github.com/EKA2L1/EKA2L1.git)|e5d99dae2a4539f5836fcf6462c4a0ee5f387901|Dec 27, 2026
Emulators|[flycast](https://github.com/flyinghead/flycast.git)|fca27f0acddac84e997ecf4bfb2e6e12a8df8ecc|Dec 27, 2026
Emulators|[hatari](http://github.com/hatari/hatari)|7deb4ff4c41bfafcf0cd5f0da0281d5e10269ef1|Dec 27, 2026
Emulators|[tarvos](http://github.com/Hancock33/tarvos)|2.0.3|Dec 27, 2026
Emulators|[tsugaru](http://github.com/captainys/TOWNSEMU)|2161d9edfe2d0c891fd8c9b624f5e9a6cb02424f|Dec 27, 2026
Ports|[dxx-rebirth](http://github.com/dxx-rebirth/dxx-rebirth)|3701664cf381e2ddef28c79ee9aa304b3d08d293|Dec 27, 2026
Utils|[syncthing](http://github.com/syncthing/syncthing)|v2.2.1-rc.2|Dec 27, 2026
Controllers|[sdl2-gamecontrollerdb](http://github.com/mdqinc/SDL_GameControllerDB)|ad9777100860e892d4970b7061e0efddd08f9f8a|Dec 27, 2026
Controllers|[xpi_gamecon_rpi](http://github.com/hancock33/piboycontrols)|8b2ec9b36c0c7aee7a51edd88388b145594ae0d7|Dec 27, 2026
Engines|[openxr-sdk](http://github.com/KhronosGroup/OpenXR-SDK-Source)|release-1.1.67|Dec 27, 2026
Emulators|[libretro-amiberry](https://github.com/BlitterStudio/amiberry.git)|v8.6.1|Dec 27, 2026
Emulators|[libretro-beetle-pce](http://github.com/libretro/beetle-pce-libretro)|9d29fc8ba166da895ea883bf70eba8cfc9b759d1|Dec 27, 2026
Emulators|[libretro-flycast](https://github.com/flyinghead/flycast.git)|fca27f0acddac84e997ecf4bfb2e6e12a8df8ecc|Dec 27, 2026
Emulators|[libretro-swanstation](http://github.com/libretro/swanstation)|b3ba8349cb284da25ee05404818bfc533711fa47|Dec 27, 2026
Emulationstation|[es-theme-carbon](http://github.com/hancock33/es-theme-carbon)|58ac1ee585708e6f24da21399f2b2e85d89bd344|Dec 26, 2026
Emulators|[cemu](https://github.com/cemu-project/Cemu.git)|f1e764eabd1c14e367659ba1fae3b03383105ed2|Dec 26, 2026
Emulators|[ryujinx](https://git.ryujinx.app/projects/Kenji-NX.git)|b3ac3f61d2581e1c94eb1181d01b52030e499b88|Dec 26, 2026
Emulators|[shadps4-qtlauncher](https://github.com/shadps4-emu/shadps4-qtlauncher.git)|3bf20a1c80e8d8aa582479c2c0318ffc4abe5c91|Dec 26, 2026
Ports|[opengoal](http://github.com/open-goal/jak-project)|v0.4.3|Dec 26, 2026
Ports|[openjkdf2](https://github.com/shinyquagsire23/OpenJKDF2.git)|c2bacb4fd4ec8df390c3080ba879764a53c0d403|Dec 26, 2026
Ports|[taradino](http://github.com/fabiangreffrath/taradino)|25cb1f688aeb03072009266e7dff6fe6192ad5e0|Dec 26, 2026
Sources|[libretro-mame-src](http://github.com/hancock33/lr-mame)|201692b36c4c4e61f1d430595d3c63a025a1dfd6|Dec 26, 2026
Streaming|[moonlight-embedded](https://github.com/moonlight-stream/moonlight-embedded.git)|4c2d95a92c9f3886fca4f54b4330fb5ce27e7679|Dec 26, 2026
Engines|[libdof](http://github.com/jsm174/libdof)|0001281bca3d217888419d541d47e8045b00d1b7|Dec 26, 2026
Ports|[openlara](http://github.com/XProger/OpenLara)|ccfe2502f32e33a4b85c2e6bf5a830714065322e|Dec 26, 2026
Emulators|[libretro-dolphin](https://github.com/libretro/dolphin.git)|d53ba41be239378f32b449d3afb28ce0bd1baf8b|Dec 26, 2026
Emulators|[libretro-nestopia](http://github.com/libretro/nestopia)|f7f5868259ded630f4d6a6cb5837d11425b37864|Dec 26, 2026
Emulators|[libretro-ps2](http://github.com/libretro/parallel-ps2)|a28c11eaa79e4a25cc7d593d1af1c4c96d698007|Dec 26, 2026
Emulators|[libretro-vecx](http://github.com/libretro/libretro-vecx)|12140f798801cff7e4d132b4eb6f0483538ed243|Dec 26, 2026
Emulators|[libretro-wasm4](https://github.com/aduros/wasm4)|912008e790966f6302c95e352f465b602c5c6fd5|Dec 26, 2026
Emulators|[glsl-shaders](http://github.com/libretro/glsl-shaders)|4e970d4c16a9ea46ae3426d9c339a47326d85082|Dec 26, 2026
Emulators|[lichii](http://github.com/zortos293/Lichii)|build-817|Dec 25, 2026
Ports|[catacombgl](http://github.com/ArnoAnsems/CatacombGL)|5f1f9ef10f65c12ad6f3c49c8c3728babdde66bd|Dec 25, 2026
Ports|[spacecadetpinball-hd](http://github.com/Abzac/Space-Cadet-HD-Remastered)|v7.6.2|Dec 25, 2026
Utils-host|[rgbds](http://github.com/gbdev/rgbds)|v1.0.5|Dec 25, 2026
Controllers|[logi-wheel](http://github.com/mescon/logitech-trueforce-linux-driver)|v0.43.7|Dec 25, 2026
Controllers|[logitech-trueforce](http://github.com/mescon/logitech-trueforce-linux-driver)|v0.43.7|Dec 25, 2026
Ports|[xash3d-fwgs](https://github.com/FWGS/xash3d-fwgs.git)|2ff75a9b7d9e5afc5c7f9593fc3ca6f89c6d4df4|Dec 25, 2026
Emulators|[libretro-beetle-wswan](http://github.com/libretro/beetle-wswan-libretro)|77d26500ac23f7d30ecfd4014a9ce2bdcbe67963|Dec 25, 2026
Emulators|[libretro-fmsx](http://github.com/libretro/fmsx-libretro)|5c468ef2972ae74f20b14e9840f470f3e977b0ca|Dec 25, 2026
Emulators|[libretro-gambatte](http://github.com/libretro/gambatte-libretro)|5ab5012179b54dd2f8c142f324d3e714c98cecac|Dec 25, 2026
Emulators|[libretro-nuance](https://github.com/andkrau/NuanceResurrection.git)|b9d621112246328fb30acee166e61d1227c89869|Dec 25, 2026
Audio|[wildmidi](http://github.com/Mindwerks/wildmidi)|wildmidi-0.5.2|Dec 24, 2026
Emulators|[gopher64](https://github.com/gopher64/gopher64)|v1.2.8|Dec 24, 2026
Firmwares|[alllinuxfirmwares](https://www.kernel.org/pub/linux/kernel/firmware)|20261224|Dec 24, 2026
Libraries|[libdovi](http://github.com/quietvoid/dovi_tool)|2.3.5|Dec 24, 2026
Ports|[devilutionx](http://github.com/diasurgical/devilutionX)|fa5123e2561f65ab6318999c371041b47a041ee9|Dec 24, 2026
Ports|[omf2097](http://github.com/omf2097/openomf)|5020ef34cefc0f97815966b76ea9a522cc640c14|Dec 24, 2026
Ports|[vcmi](https://github.com/vcmi/vcmi.git)|1.8.0|Dec 24, 2026
Python|[python-pygame2](http://github.com/pygame-community/pygame-ce)|2.5.9|Dec 24, 2026
Ports|[trx](http://github.com/LostArtefacts/TRX)|trx-1.13|Dec 24, 2026
Emulators|[libretro-anybor](http://github.com/retrodiv/AnyBOR-libretro)|844e0386c2b352de04713e472bcdb45265e13579|Dec 24, 2026
Emulators|[libretro-beetle-saturn](http://github.com/libretro/beetle-saturn-libretro)|863e8760cc0a5017419b693821b18b1279f52272|Dec 24, 2026
Emulators|[libretro-blastem](http://github.com/libretro/blastem)|efdf9c9018ad8cba7700cd19b9b706da12aa9f0a|Dec 24, 2026
Emulators|[libretro-melonds](http://github.com/libretro/melonds)|e67278ed388452bce6d41b54180d26065fd65e21|Dec 24, 2026
Emulators|[arcadeduck](http://github.com/StillJC/ArcadeDuck)|1bb12d9330589184965e71e370751a0c1a0854c0|Dec 23, 2026
Emulators|[shadps4](https://github.com/shadps4-emu/shadPS4.git)|v.0.22.0|Dec 23, 2026
Emulators|[sugarbox](https://github.com/Tom1975/SugarboxV2.git)|f311717d4faddd8de189600c4357f7ce6ef80ca3|Dec 23, 2026
Emulators|[vice](http://github.com/VICE-Team/svn-mirror)|r46552|Dec 23, 2026
Emulators|[xenia-edge-patches](http://github.com/xenia-canary/game-patches)|d8d5817a7ab6972664eb99cefea566d2357799a8|Dec 23, 2026
Firmwares|[firmware-armbian](http://github.com/armbian/firmware)|0fd4fb898218bca0624868aedefa4c1ed87570d3|Dec 23, 2026
Ports|[theforceengine](http://github.com/TheForceEngine/TheForceEngine)|v.1.30.100|Dec 23, 2026
Engines|[easyrpg-player](http://github.com/EasyRPG/Player)|49822362ff4fa3c9cae17d52625fdd8096e83498|Dec 23, 2026
Emulators|[libretro-easyrpg](https://github.com/EasyRPG/Player.git)|49822362ff4fa3c9cae17d52625fdd8096e83498|Dec 23, 2026
Emulators|[libretro-eka2l1](https://github.com/WizzardSK/eka2l1-libretro.git)|1afc5f9d4c5cb83bd988e1da70c62886ff3850c0|Dec 23, 2026
Boot|[openabl](https://github.com/OpenHandheldCollective/OpenABL/releases)|v1.4|Dec 22, 2026
Desktop|[gamescope](https://github.com/ValveSoftware/gamescope)|3.17.4|Dec 22, 2026
Emulators|[pcsx2x6](http://github.com/PS2Homebrew-arcade/pcsx2x6)|v0.4.2|Dec 22, 2026
Emulators|[ppsspp](https://github.com/hrydgard/ppsspp.git)|v2.0.2|Dec 22, 2026
Engines|[lightspark](http://github.com/lightspark/lightspark)|5f61fc6f16c35cff68339f149d245c7cd587ee67|Dec 22, 2026
Firmwares|[rpi-utils](http://github.com/raspberrypi/utils)|c766eb31efe79da8ad9043ca058351f3811f0382|Dec 22, 2026
Libraries|[tomlplusplus](http://github.com/marzer/tomlplusplus)|v3.5.2|Dec 22, 2026
Ports|[sdlpop](http://github.com/NagyD/SDLPoP)|aa2a17b55aaa89d52fa8ad8bf632fc2cc41ed818|Dec 22, 2026
Utils|[mangohud](http://github.com/flightlessmango/MangoHud)|v0.8.5-rc2|Dec 22, 2026
Controllers|[hid-tmff2](http://github.com/Kimplul/hid-tmff2)|431d0b63e2b7bbd51251f07a5a65adb67b980564|Dec 22, 2026
Engines|[liblcf](http://github.com/EasyRPG/liblcf)|2df84eb9dc9ce239dc0627763f7e4c92e9a2aabb|Dec 22, 2026
Engines|[libaltsound](http://github.com/vpinball/libaltsound)|63cd11367f48261369c02f43389eec136e4d9e40|Dec 22, 2026
Emulators|[libretro-ppsspp](https://github.com/hrydgard/ppsspp.git)|v2.0.2|Dec 22, 2026
Ports|[etlegacy](https://github.com/etlegacy/etlegacy.git)|5ad5dd2a65af708fbbdbfac0bdd3714f8908ca9b|Dec 21, 2026
Ports|[supertux2](https://github.com/SuperTux/supertux.git)|372379e60b53ceb8d77dc9d74e3a69d2e17bf2dd|Dec 21, 2026
Python|[python-adafruit-blinka](https://files.pythonhosted.org/packages/57/38/be6baa6fa86d61fc6a5a1752baf781c9fd7255157be7cf1e206e5685ce2d)|10.6.0|Dec 21, 2026
Wine|[wine-proton](http://github.com/CachyOS/wine-cachyos)|cachyos-11.0-20261221-proton-dev|Dec 21, 2026
Engines|[libdmdutil](http://github.com/vpinball/libdmdutil)|4e949b92bef9fd2e3ac5460c54d088d097243f07|Dec 21, 2026
Emulators|[libretro-chailove](https://github.com/libretro/libretro-chailove.git)|37fd6e7f8dc57191471a480c80ef819d9238e7e1|Dec 21, 2026
Emulators|[libretro-skyemu](http://github.com/skylersaleh/SkyEmu)|c40cef7797143a37ae57dc771cd32899e02191f9|Dec 21, 2026
Libraries|[appstream](http://github.com/ximion/appstream)|v1.2.4|Dec 20, 2026
Ports|[stalker](https://github.com/OpenXRay/xray-16.git)|2a8e51405682f9aae63c184a8174b6862ef8ef5d|Dec 20, 2026
Controllers|[db9_gpio_rpi](http://github.com/marqs85/db9_gpio_rpi)|de7de231f7449438ac4571e2a0293cafbb41912e|Dec 20, 2026
Emulators|[libretro-genesisplusgx](http://github.com/ekeeke/Genesis-Plus-GX)|6f6d34f43e4bb691588361f99f0733b78424c698|Dec 20, 2026
Libraries|[asio](http://github.com/chriskohlhoff/asio)|asio-1-40-0|Dec 19, 2026
Ports|[stuntcar](http://github.com/ptitSeb/stuntcarremake)|bceb480a15231fdce4ab5e07d3ab886dc021bae6|Dec 19, 2026
Wine|[wine-custom](http://github.com/Hancock33/wine-tkg-batocera)|12.0rc3|Dec 19, 2026
Emulators|[libretro-cannonball](http://github.com/libretro/cannonball)|2e3aa8b7cc447e803be93b2222eacdfacd4e5ddc|Dec 19, 2026
Emulators|[libretro-zcdi](http://github.com/pastisme/zcdi)|b098fe2db3184b54dd8b58c2919d600b12487cf1|Dec 19, 2026
Emulators|[opencdi](http://github.com/sigsantilio/opencdi)|v0.4.6|Dec 18, 2026
Emulators|[pcsx2-patches](http://github.com/PCSX2/pcsx2_patches)|1b2f9080d45ea626df84b818bcedf23c6edd635b|Dec 18, 2026
Emulators|[libretro-dosbox-pure](https://codeberg.org/schelling/dosbox-pure.git)|9f829672c0260b2cf0171a2fd2a297ae85a7dc51|Dec 18, 2026
Emulators|[libretro-doublecherrygb](http://github.com/TimOelrichs/doublecherryGB-libretro)|6be19af844e7d443aeaeae5bde9bb5d8714fa4f8|Dec 18, 2026
Emulators|[libretro-opencdi](http://github.com/sigsantilio/opencdi)|v0.4.6|Dec 18, 2026
Emulators|[clk](http://github.com/TomHarte/CLK)|2026-12-17|Dec 17, 2026
Utils|[clevis](http://github.com/latchset/clevis)|c2bbb0c856ec5956f0d4bc54ecaa245e9a8439e1|Dec 17, 2026
Engines|[bgfx](http://github.com/bkaradzic/bgfx.cmake)|v1.178.9699-627|Dec 17, 2026
Emulators|[libretro-odin](https://github.com/WizzardSK/odin-libretro.git)|4fe651b5a7ed4b976f4b327e092349ecfe67d41e|Dec 17, 2026
Engines|[python-pyxel](http://github.com/kitao/pyxel)|v3.0.8|Dec 16, 2026
Firmwares|[rpi-eeprom](http://github.com/raspberrypi/rpi-eeprom)|21f50c3f080d2429ecb0d29f5a428ebb6c234dc8|Dec 16, 2026
Emulators|[retroarch-assets](http://github.com/libretro/retroarch-assets)|dd61d066d981ee34a7dc9ca56d98b78dcaa30855|Dec 16, 2026
Emulators|[libretro-opera](http://github.com/libretro/opera-libretro)|ad9d717a44076282f059830ddf52f716bbd844d2|Dec 16, 2026
Emulators|[azahar](https://github.com/azahar-emu/azahar.git)|2128.0-alpha1|Dec 15, 2026
Ports|[vkquake](http://github.com/Novum/vkQuake)|1.38.0|Dec 15, 2026
Emulators|[libretro-azahar](https://github.com/azahar-emu/azahar.git)|2128.0-alpha1|Dec 15, 2026
Emulators|[libretro-freeintv](http://github.com/libretro/freeintv)|73d7dc863e0cadc798c0cdf110901dd0a0ed8c36|Dec 15, 2026
Emulators|[libretro-gw](http://github.com/libretro/gw-libretro)|864cffd1a73acfecc79c9e9daec9f45d71b44efd|Dec 15, 2026
Emulators|[ymir](https://github.com/ymir-emu/Ymir)|v0.4.3|Dec 14, 2026
Network|[aic8800](http://github.com/radxa-pkg/aic8800)|5.0+git20260123.5f7be68d-12|Dec 14, 2026
Emulators|[libretro-81](http://github.com/libretro/81-libretro)|23d3c04f6b0ad608a70a6a958aa2164952a35444|Dec 14, 2026
Emulators|[libretro-pc88](http://github.com/libretro/quasi88-libretro)|f1a4c794db12206c8b399e95b3a4285ca3a05443|Dec 14, 2026
Emulators|[dsperate](http://github.com/beebono/DSperate)|v4.6.0|Dec 13, 2026
Emulators|[snes9x](https://github.com/snes9xgit/snes9x.git)|e466fef5b122825090097eb78370638d554fd492|Dec 13, 2026
Engines|[thextech](https://github.com/TheXTech/TheXTech)|v1.7.4.3|Dec 13, 2026
Engines|[tic80](https://github.com/nesbox/TIC-80.git)|3f80fb39cdb07e1d4d71ec631edae0b6dc94dd21|Dec 13, 2026
Kodi|[kodi-resource-language-de_de](https://mirrors.kodi.tv/addons/piers/resource.language.de_de)|11.0.114|Dec 13, 2026
Kodi|[kodi-resource-language-es_es](https://mirrors.kodi.tv/addons/piers/resource.language.es_es)|11.0.111|Dec 13, 2026
Kodi|[kodi-resource-language-fr_fr](https://mirrors.kodi.tv/addons/piers/resource.language.fr_fr)|11.0.112|Dec 13, 2026
Kodi|[kodi-resource-language-it_it](https://mirrors.kodi.tv/addons/piers/resource.language.it_it)|11.0.114|Dec 13, 2026
Kodi|[kodi-resource-language-sv_se](https://mirrors.kodi.tv/addons/piers/resource.language.sv_se)|11.0.107|Dec 13, 2026
Kodi|[kodi-resource-language-tr_tr](https://mirrors.kodi.tv/addons/piers/resource.language.tr_tr)|11.0.99|Dec 13, 2026
Emulators|[libretro-o2em](http://github.com/libretro/libretro-o2em)|14629e951febf3ff15d3ecb47cc8b4d010e8f535|Dec 13, 2026
Emulators|[libretro-pcsx](http://github.com/libretro/pcsx_rearmed)|e18c57469424764a191275868fa292da5899cb42|Dec 13, 2026
Emulators|[libretro-picodrive](https://github.com/libretro/picodrive.git)|dbdec263599e9aed2a845899ee7e2c32ee74ef0c|Dec 13, 2026
Emulators|[libretro-pocketsnes](http://github.com/libretro/snes9x2002)|42779d0fae5da7cb66a5fef21f504a079078d91a|Dec 13, 2026
Emulators|[libretro-snes9x](http://github.com/libretro/snes9x)|af870e0e46e02c64818d02db221040cc06d4aafc|Dec 13, 2026
Emulators|[libretro-tic80](https://github.com/nesbox/TIC-80.git)|3f80fb39cdb07e1d4d71ec631edae0b6dc94dd21|Dec 13, 2026
Emulators|[libretro-xmil](http://github.com/libretro/xmil-libretro)|b04001664e6f2620e04bc5408b3decda4a185f54|Dec 13, 2026
Emulators|[libretro-yabause](http://github.com/libretro/yabause)|80f30ebb54f5799b5eab577cef4fffb94c9f5ece|Dec 13, 2026
Emulators|[xenia-edge-xstorage](http://github.com/AdrianCassar/TitleManagedStorageArchiveXbox360)|f7f5c72f2a9f41d28fef2b927639eaf3102111c3|Dec 12, 2026
Libraries|[wxwidgets](https://github.com/wxWidgets/wxWidgets)|v3.4.0|Dec 12, 2026
Ports|[eduke32](https://voidpoint.io/terminx/eduke32/-/archive/)|1ca05156a456ee0a60a6a0cb1c73c814369bea8c|Dec 12, 2026
Ports|[nblood](http://github.com/NBlood/NBlood)|r14397|Dec 12, 2026
Engines|[libserum](http://github.com/PPUC/libserum)|v3.0.0|Dec 12, 2026
Desktop|[batocera-onscreen-keyboard](http://github.com/jjsullivan5196/wvkbd)|v0.21.1|Dec 11, 2026
Utils|[fdupes](http://github.com/adrianlopezroche/fdupes)|v2.5.2|Dec 11, 2026
Engines|[libfreeimage](http://github.com/toxieainc/freeimage)|83518b2ad1d03c46274531cc28cd262bc19f59dc|Dec 11, 2026
Gpu|[vulkan-validationlayers](http://github.com/KhronosGroup/Vulkan-ValidationLayers)|vulkan-sdk-1.4.370.0|Dec 11, 2026
Emulators|[libretro-panda3ds](https://github.com/wheremyfoodat/Panda3DS.git)|0e9550ec072e9236edb883349f97b96d60a24822|Dec 11, 2026
Emulators|[melonds](http://github.com/melonDS-emu/melonDS)|068ef39083b4983819ee4ee25c748ff4be59f049|Dec 10, 2026
Controllers|[umtool](http://github.com/katie-snow/Ultimarc-linux)|8585b7c5c74058aade9e5af753af887d751eed0d|Dec 10, 2026
Ports|[sonic-mania](https://github.com/RSDKModding/Sonic-Mania-Decompilation)|a6daef9262660291bcb52571c52eb57bf19ee60c|Dec 10, 2026
Audio|[cubeb](http://github.com/mozilla/cubeb)|a68c2574424a06f2058936b3e9aaca0c6cc655d3|Dec 09, 2026
Emulators|[fsuae](http://github.com/FrodeSolheim/fs-uae)|v5.0.8|Dec 09, 2026
Emulators|[openraven](http://github.com/wuzzy450/OpenRaven)|v1.1.5|Dec 09, 2026
Network|[uwe5622](http://github.com/armbian/uwe5622)|42f2b31c8e10364213c3b284f87e8ae0fe70dd39|Dec 09, 2026
Utils|[rclone](http://github.com/rclone/rclone)|v1.76.1|Dec 09, 2026
Emulators|[mupen64plus-audio-sdl](http://github.com/mupen64plus/mupen64plus-audio-sdl)|2622ef76a67264c0576a5e7dd81d13a564937207|Dec 09, 2026
Emulators|[mupen64plus-input-sdl](http://github.com/mupen64plus/mupen64plus-input-sdl)|744d5c02840dbcaad2e8ebbd762409328fc536cd|Dec 09, 2026
Emulators|[mupen64plus-rsp-hle](http://github.com/mupen64plus/mupen64plus-rsp-hle)|ca44fa35480c337c3c927bfb6fe39c0748180a8e|Dec 09, 2026
Emulators|[mupen64plus-ui-console](http://github.com/mupen64plus/mupen64plus-ui-console)|53926825bbefafa128e035e6ce05fb2f129065b4|Dec 09, 2026
Emulators|[mupen64plus-video-glide64mk2](http://github.com/mupen64plus/mupen64plus-video-glide64mk2)|8eef889c106c24322c4fa4b681b0a91858549846|Dec 09, 2026
Emulators|[mupen64plus-video-rice](http://github.com/mupen64plus/mupen64plus-video-rice)|d59b63b2edf8a6946ec47be645ad62a75ad7b3aa|Dec 09, 2026
Gpu|[stenzek-shaderc](http://github.com/stenzek/shaderc)|0465ccb0128d8493dffb566fa8e30b3754b31ab4|Dec 09, 2026
Ports|[cs16-client](https://github.com/FWGS/cs16-client.git)|95d69f01dfb117605fe0d5e002f592247bf0875f|Dec 09, 2026
Emulators|[libretro-cap32](http://github.com/libretro/libretro-cap32)|53ad3c3757fb8a7db1e77188248414be21ae20a0|Dec 09, 2026
Emulators|[libretro-lutro](http://github.com/libretro/libretro-lutro)|7784e02033bf9d786ba55ea1fd33cb0c06fc66b4|Dec 09, 2026
Emulators|[libretro-px68k](http://github.com/libretro/px68k-libretro)|d61c37ba7d744137642d0f871fd2296ac3337527|Dec 09, 2026
Wine|[dxvk](https://github.com/doitsujin/dxvk/releases)|v3.2.1|Dec 08, 2026
Controllers|[xpadneo](http://github.com/atar-axis/xpadneo)|b4af7636ed62c952e8ac1c7e224cc57709afc01c|Dec 08, 2026
Python|[python-hidapi](https://files.pythonhosted.org/packages/c0/9a/ee9ba032dd4461652ed0e4b58db9da04a6747f79a5841a0c0fc5ae1def67)|0.16.0|Dec 07, 2026
Emulators|[mupen64plus-core](http://github.com/mupen64plus/mupen64plus-core)|eb403312affbf1e17ad3338367e9a998b2dc90a0|Dec 07, 2026
Libraries|[gamenetworkingsockets](https://github.com/ValveSoftware/GameNetworkingSockets)|27706bd740db333167f4c6b7f7bf7723479f8aaa|Dec 05, 2026
Wine|[d7vk](https://github.com/WinterSnowfall/d7vk/releases)|v2.5|Dec 05, 2026
Gpu|[vulkan-utility-libraries](http://github.com/KhronosGroup/Vulkan-Utility-Libraries)|vulkan-sdk-1.4.370.0|Dec 05, 2026
Emulators|[libretro-clownmdemu](https://github.com/Clownacy/clownmdemu-libretro.git)|a4e557c73258e890fd94542d88c6249d8d98ed75|Dec 05, 2026
Wine|[vkd3d-proton](https://github.com/HansKristian-Work/vkd3d-proton/releases)|v3.2|Dec 04, 2026
Gpu|[spirv-reflect](http://github.com/KhronosGroup/SPIRV-Reflect)|vulkan-sdk-1.4.370.0|Dec 04, 2026
Emulators|[gametank-emulator](https://github.com/clydeshaffer/GameTankEmulator)|fe1fff3b3e9c8cd4e294e622bd571ac41e5b40f5|Dec 03, 2026
Emulators|[odin](http://github.com/Tovarichtch/Odin)|v0.1.2|Dec 03, 2026
Looks|[odin-bezels](https://github.com/Tovarichtch/Odin/releases)|v0.1.2|Dec 03, 2026
Toolchain|[toolchain-optional-linaro-aarch64-elf](https://dl.armbian.com/_toolchain)|7.3.1-2018.05|Dec 03, 2026
Toolchain|[toolchain-optional-xpack-riscv-none-embed](https://dl.armbian.com/_toolchain)|8.3.0-1.2|Dec 03, 2026
Utils|[box64](http://github.com/ptitseb/box64)|v0.4.5-2|Dec 03, 2026
Gpu|[shaderc](http://github.com/google/shaderc)|v2026.5|Dec 03, 2026
Emulators|[libretro-beetle-vb](http://github.com/libretro/beetle-vb-libretro)|3d8052cfee21bf3987545edc684c37f150155d4f|Dec 03, 2026
Emulators|[libretro-colortvgame](http://github.com/d-cglt/color-tv-game-simulator)|4720d2ae8f4dc381a2bd4d6ce0402c68873058fc|Dec 03, 2026
Emulators|[libretro-mrboom](http://github.com/Javanaise/mrboom-libretro)|92d4edc59cfb2ee184c34bc7ebbe97eb3dbbefd2|Dec 03, 2026
Emulators|[gaelco-loader](http://github.com/bobbydilley/gaelco-loader)|d6d8bc4ae9fb6bcea0d1af45102a2243b509d9b3|Dec 02, 2026
Gpu|[spirv-cross](http://github.com/KhronosGroup/SPIRV-Cross)|vulkan-sdk-1.4.370.0|Dec 02, 2026
Emulators|[libretro-fuse](http://github.com/libretro/fuse-libretro)|17dc5532aa29448a764a922a1b99f57d5e308dde|Dec 02, 2026
Audio|[faudio](http://github.com/FNA-XNA/FAudio)|26.12|Dec 01, 2026
Emulators|[dosbox-x](http://github.com/joncampbell123/dosbox-x)|dosbox-x-v2026.12.01-osfree|Dec 01, 2026
Ports|[openjk](http://github.com/JACoders/OpenJK)|e0d2d8ed1901bd274dfff43bfd8ec293e069714b|Dec 01, 2026
Gpu|[glslang](http://github.com/KhronosGroup/glslang)|vulkan-sdk-1.4.370.0|Dec 01, 2026
Emulators|[libretro-geolith](http://github.com/libretro/geolith-libretro)|b165a0dfbfcb3b048f6da3f61cbeab2cc57f9a43|Dec 01, 2026
Emulators|[libretro-uzdoom](https://github.com/cscd98/UZDoom-libretro.git)|a1b4c5f09288a30881d88c592e6f1b6263c581e1|Dec 01, 2026
Emulators|[libretro-hatari](http://github.com/libretro/hatari)|97182f74909036b99ac898f9fc6b6f420a6a7941|Nov 29, 2026
Libraries|[libchdr](http://github.com/rtissera/libchdr)|72db197125ab29f1ef3bec4066884ec0e10851c8|Nov 28, 2026
Libraries|[libgme](http://github.com/libgme/game-music-emu)|0.6.6|Nov 28, 2026
Engines|[libwinevbs](http://github.com/vpinball/libwinevbs)|47d6341ecb9e6e78ee0a8bdfa22b253a111a4345|Nov 28, 2026
Emulators|[libretro-anygm](http://github.com/retrodiv/AnyGM-libretro)|959649bd1849c39c3641c5d04da9272629785818|Nov 28, 2026
Libraries|[date](http://github.com/HowardHinnant/date)|v3.0.6|Nov 27, 2026
Emulators|[libretro-beetle-pce-fast](http://github.com/libretro/beetle-pce-fast-libretro)|2e08e70fdb558ad865b738d48ffab5b03c4716e7|Nov 27, 2026
Emulators|[xemu](https://github.com/xemu-project/xemu.git)|v0.8.141|Nov 26, 2026
Firmwares|[msm-firmware-loader](https://gitlab.nura.eco/nura/msm-firmware-loader/-/archive/)|1.10.0|Nov 26, 2026
Ports|[alephone](http://github.com/Aleph-One-Marathon/alephone)|728bc217f1c74b26804a0a9e7d6fcd4f89628bad|Nov 26, 2026
Emulators|[libretro-peel3ds](https://github.com/rfandango/azahar-rf)|249b6c58e719dddc5a4aad1b5d2d432047e42320|Nov 26, 2026
Emulators|[libretro-superflappybirds](http://github.com/IgniparousTempest/libretro-superflappybirds)|a104153aa1fef9751d0acd68a81c09988c44832b|Nov 26, 2026
Emulators|[libretro-bluemsx](http://github.com/libretro/blueMSX-libretro)|75de53a3c851e1e951f09add6b59314cdf06b46b|Nov 25, 2026
Emulators|[libretro-mesen](http://github.com/libretro/Mesen)|db07fcfce64cb09e95b4c61bff39d94c457eeddb|Nov 25, 2026
Utils|[flatpak](https://github.com/flatpak/flatpak/releases)|1.19.4|Nov 24, 2026
Engines|[libzedmd](http://github.com/PPUC/libzedmd)|v0.12.0|Nov 24, 2026
Emulators|[libretro-eduke32](https://github.com/cscd98/eduke32-libretro.git)|b7ee8b3285b7f5125214a4b1fefa3d86b093b5f2|Nov 24, 2026
Emulators|[libretro-hatarib](http://github.com/bbbradsmith/hatariB)|793b4e009125c2549a27b6c63ef43d0d929b6494|Nov 24, 2026
Python|[python-adafruit-platformdetect](https://files.pythonhosted.org/packages/0b/59/6270fb41aed9aa4b0dcee3304c00db940922ceca48c9c59c7904eed73495)|3.91.0|Nov 23, 2026
Python|[python-adafruit-pureio](https://files.pythonhosted.org/packages/d5/b5/d3cc91096a0a292e25f440b44cd8cf3810318591166290e70222729cd2d6)|1.1.13|Nov 23, 2026
Emulators|[libretro-smsplus-gx](http://github.com/libretro/smsplus-gx)|ebb3fe198834b655162aed6a58cba270ff3de508|Nov 23, 2026
Boot|[uboot-rk3588](https://u-boot.osuosl.org)|2026.10|Nov 21, 2026
Ports|[uqm](https://git.code.sf.net/p/sc2/uqm)|3ec5f474b366d7ecc72bec6dfe23367520a1918d|Nov 21, 2026
Libraries|[ffmpeg-rockchip](https://github.com/nyanmisaka/ffmpeg-rockchip.git)|0dc90ed512267173074e96ba0a129c3219fd355f|Nov 20, 2026
Engines|[ruffle](http://github.com/ruffle-rs/ruffle)|v0.8.0|Nov 19, 2026
Network|[bcmdhd](http://github.com/armbian/bcmdhd-dkms)|3b12c096d0fc2e6363920e80ec6ba71618e7cd29|Nov 18, 2026
Libraries|[batocera-luajit](http://github.com/openresty/luajit2)|v2.1-20261117|Nov 17, 2026
Libraries|[ecm](http://github.com/KDE/extra-cmake-modules)|v6.33.0|Nov 16, 2026
Emulators|[libretro-race](http://github.com/libretro/RACE)|c660d9ab5aafb47aefff90182ca90d319ad9b077|Nov 16, 2026
Emulators|[xroar](https://www.6809.org.uk/xroar/dl)|1.13.1|Nov 15, 2026
Ports|[corsixth](http://github.com/CorsixTH/CorsixTH)|v0.70.3|Nov 15, 2026
Python|[python-cog](http://github.com/nedbat/cog)|v3.6.1|Nov 15, 2026
Emulators|[libretro-freej2me](http://github.com/TASEmulators/freej2me-plus)|1.53|Nov 15, 2026
Kodi|[kodi-resource-language-el_gr](https://mirrors.kodi.tv/addons/piers/resource.language.el_gr)|11.0.85|Nov 14, 2026
Kodi|[kodi-resource-language-eu_es](https://mirrors.kodi.tv/addons/piers/resource.language.eu_es)|11.0.82|Nov 14, 2026
Kodi|[kodi-resource-language-pt_br](https://mirrors.kodi.tv/addons/piers/resource.language.pt_br)|11.0.110|Nov 14, 2026
Kodi|[kodi-resource-language-zh_cn](https://mirrors.kodi.tv/addons/piers/resource.language.zh_cn)|11.0.105|Nov 14, 2026
Ports|[freedroid](http://github.com/ReinhardPrix/FreedroidClassic)|d031e4ed4c8a7d50c8d86ef07a1c303811c902f1|Nov 14, 2026
Gpu|[nvidia-open-driver](https://us.download.nvidia.com/XFree86/Linux-x86)|620.85.02|Nov 14, 2026
Gpu|[nvidia580-legacy-driver](https://download.nvidia.com/XFree86/Linux-x86)|580.196.11|Nov 14, 2026
Gpu|[rockchip-rga](http://github.com/JeffyCN/mirrors)|20e4758717b17edef8e5002cfa701fd0397fd150|Nov 13, 2026
Network|[swt6621s](http://github.com/Novice-PG/swt6621s)|e49829a8919391af5d564245b3292544480bbb16|Nov 12, 2026
Python|[wiringop-python](https://github.com/orangepi-xunlong/wiringOP-Python.git)|d5486a94063a2033c6bf0b2a61e7f12602541da4|Nov 12, 2026
Utils|[cabextract](http://github.com/kyz/libmspack)|v1.12|Nov 12, 2026
Emulators|[linuxloader](http://github.com/lindbergh-loader/linuxloader)|v3.0.15|Nov 11, 2026
Libraries|[libfyaml](http://github.com/pantoniou/libfyaml)|v1.0.0-rc2|Nov 11, 2026
Ports|[avp](http://github.com/atsb/NakedAVP)|3492a6823b5889c29bd769ba45d82008d6593a18|Nov 09, 2026
Audio|[munt](http://github.com/munt/munt)|libmt32emu_2_8_6|Nov 08, 2026
Ports|[ecwolf](https://github.com/ECWolfEngine/ECWolf.git)|8fbaf4e47c2e0314840bed557287bd505c80d7ce|Nov 08, 2026
Utils|[amvdec-tee](http://github.com/LibreELEC/amvdec-tee)|b9b865669d5ef7e3d758040dcb3ace38c9a9aed9|Nov 08, 2026
Controllers|[joycond](http://github.com/DanielOgorchock/joycond)|4fe23eed61965e951402520d872ab497c8c93703|Nov 08, 2026
Ports|[hlsdk-xash3d](https://github.com/FWGS/hlsdk-portable.git)|7ec223cfd29e0c20d8e52927dcc3d0c27d9ca7ac|Nov 08, 2026
Ports|[hlsdk-xash3d-dmc](https://github.com/FWGS/hlsdk-portable.git)|1f5582858b5af877cd203656a6aba6090506831b|Nov 08, 2026
Ports|[hlsdk-xash3d-opfor](https://github.com/FWGS/hlsdk-portable.git)|c3d8dd6f729adeda87d4ce73d4b2de989cd81b93|Nov 08, 2026
Utils|[7zip](https://github.com/ip7z/7zip/releases)|26.06|Nov 07, 2026
Ports|[hlsdk-xash3d-bshift](https://github.com/FWGS/hlsdk-portable.git)|d071f318e6271168efc330c8186f4e8bd5222418|Nov 07, 2026
Engines|[libframeutil](http://github.com/ppuc/libframeutil)|aa2a26dc8e852cff710e398d50cd8574460e6c5f|Nov 06, 2026
Engines|[libvni](http://github.com/PPUC/libvni)|c878f7dbfd9e9cec33bcbf0e896f1188a01933b8|Nov 06, 2026
Emulators|[x360db](https://raw.githubusercontent.com/xenia-manager/x360db/)|3a673638ca22bd78a4768f3d7730dceb40e9ec32|Nov 5, 2026
Emulators|[libretro-gp32emu](http://github.com/gameblabla/gp32emu)|6e5091f115fb1976f128a9696f59b2e421eb62b0|Nov 04, 2026
Emulators|[libretro-gametank](http://github.com/SundownerSport/gametank-libretro)|v1.0.2|Nov 02, 2026
Emulators|[libretro-sameboy](http://github.com/LIJI32/SameBoy)|ea667ad79aa28409f034b1fd6da7304e1844750d|Nov 02, 2026
Ports|[raze](http://github.com/ZDoom/Raze)|fa99ac62924d5b2cbb67f46b932bd6acf8952b63|Nov 01, 2026
Emulators|[dosbox-staging](http://github.com/dosbox-staging/dosbox-staging)|v0.83.1|Oct 31, 2026
Emulators|[libretro-p2000t](http://github.com/p2000t/M2000)|dd0e04b12526e79ffd4dec27ba8969f36a627e9d|Oct 31, 2026
Desktop|[labwc](http://github.com/labwc/labwc)|0.20.3|Oct 30, 2026
Wine|[dxvk-nvapi](https://github.com/jp7677/dxvk-nvapi/releases)|v0.9.3|Oct 30, 2026
Controllers|[jstest2](http://github.com/Grumbel/sdl-jstest)|fb44667c08aeca839a63bef6464aeade2c2d4e27|Oct 30, 2026
Emulators|[libretro-dice](http://github.com/mittonk/dice-libretro)|b557d861eb9502799b865a98d794fb81da10ba17|Oct 30, 2026
Emulators|[libretro-pd777](http://github.com/mittonk/pd777)|13910d1cf8b139b7560fc61f7a2e0f6c95e407e5|Oct 30, 2026
Libraries|[pipewire-ffmpeg-plugins](http://github.com/PipeWire/pipewire)|$(PIPEWIRE_VERSION)|Oct 29, 2026
Emulators|[libretro-yabasanshiro](http://github.com/KMFDManic/Phaenon-Xtreme)|1cfb8fb3f4c17f8bb68ff415f4956f9903bcf8e0|Oct 29, 2026
Emulators|[openmsx](http://github.com/openMSX/openMSX)|RELEASE_22_0|Oct 28, 2026
Libraries|[iir](http://github.com/berndporr/iir1)|1.11.1|Oct 27, 2026
Emulators|[libretro-vircon32](http://github.com/vircon32/vircon32-libretro)|8b4ff35efb0f3a4c2599fa85ec0e588713f83182|Oct 25, 2026
Hardware|[ledspicer](http://github.com/meduzapat/LEDSpicer)|0.7.8|Oct 24, 2026
Libraries|[kddockwidgets](http://github.com/KDAB/KDDockWidgets)|v2.5.1|Oct 23, 2026
Core|[batocera-settings](http://github.com/batocera-linux/mini_settings)|0.0.6|Oct 21, 2026
Desktop|[wtype](http://github.com/atx/wtype)|v0.5|Oct 20, 2026
Python|[python-adafruit-circuitpython-typing](https://files.pythonhosted.org/packages/9e/13/b66acdc7439bc8c03650d01d7f5a01f1a73d4a3cbde7e4d9ac8996dcb1b8)|1.13.0|Oct 20, 2026
Wine|[gxvk](https://github.com/CkNoSFeRaTU/gxvk/releases)|v0.1|Oct 17, 2026
Ports|[cdogs](http://github.com/cxong/cdogs-sdl)|2.5.0|Oct 16, 2026
Audio|[rtmidi](http://github.com/thestk/rtmidi)|6.1.0|Oct 15, 2026
Audio|[wm8960-audio-hat](http://github.com/waveshareteam/WM8960-Audio-HAT)|d4915ac97730e78e43f985dabcf3903e85eb8b0a|Oct 15, 2026
Kodi|[kodi-pvr-freebox](http://github.com/aassif/pvr.freebox)|22.2.2-Piers|Oct 14, 2026
Emulators|[libretro-emuscv](http://gitlab.com/MaaaX-EPOCH84/libretro-emuscv)|33900ce24f45c429b533fdae7844e04d64a9a1b9|Oct 14, 2026
Audio|[libxmp](http://github.com/libxmp/libxmp)|libxmp-4.7.4|Oct 10, 2026
Engines|[scummvm](http://github.com/scummvm/scummvm)|v2026.4.0|Oct 10, 2026
Emulators|[libretro-scummvm](http://github.com/scummvm/scummvm)|v2026.4.0|Oct 10, 2026
Controllers|[lightguns-games-precalibrations](http://github.com/batocera-linux/lightguns-games-precalibrations)|cdaf9ac06422f06bf89a34eab62676f90f3c6f0a|Oct 08, 2026
Firmwares|[meson-firmware](http://github.com/LibreELEC/meson-firmware)|662b843714ac18e92b19887fadc8d8b3d94fc814|Oct 07, 2026
Firmwares|[sound-open-firmware](https://github.com/thesofproject/sof-bin/releases)|v2026.09.2|Oct 07, 2026
Emulators|[libretro-beetle-supergrafx](http://github.com/libretro/beetle-supergrafx-libretro)|9c11dcd213a79d57d2c86313971631af801f2cdc|Oct 06, 2026
Audio|[chromebook-linux-audio](http://github.com/WeirdTreeThing/chromebook-linux-audio)|84b700e271145df82ae71d0497af11705a2bb166|Oct 05, 2026
Boot|[uboot-anbernic-h700](https://u-boot.osuosl.org)|2026.10|Oct 05, 2026
Boot|[uboot-multiboard](https://u-boot.osuosl.org)|2026.10|Oct 05, 2026
Boot|[uboot-rk3326-mainline](https://u-boot.osuosl.org)|2026.10|Oct 05, 2026
Boot|[uboot-rk3562](https://u-boot.osuosl.org)|2026.10|Oct 05, 2026
Boot|[uboot-rk356x](https://u-boot.osuosl.org)|2026.10|Oct 05, 2026
Boot|[uboot-rk3576](https://u-boot.osuosl.org)|2026.10|Oct 05, 2026
Emulators|[xemu-chihiro](https://github.com/Tovarichtch/xemu.git)|e66fe47cdaa781966ffd9a7112200ade04c1a531|Oct 03, 2026
Emulators|[libretro-neocd](http://github.com/libretro/neocd_libretro)|b1e04c738cb48a1dae0574b8877f6a116d270ca1|Oct 03, 2026
Emulators|[libretro-zesarpcw](http://github.com/retrodiv/ZEsarPCW-libretro)|23af8913c0ff22b9d89646ca9f98660db17f0057|Oct 03, 2026
Emulators|[libretro-mupen64plus-next](http://github.com/libretro/mupen64plus-libretro-nx)|8623e490a8773fcb6c10f424cebbdb0ac44e88ea|Oct 01, 2026
Ports|[cgenius](https://github.com/gerstrong/Commander-Genius)|58a3c4fd0782fa2a087e38a039599b2ecf69ccc9|Sept 30, 2026
Emulators|[libretro-lowresnx](http://github.com/timoinutilis/lowres-nx)|63d5988f74e1eea2ecd6ea0445a8ce260b0a9822|Sept 30, 2026
Firmwares|[firmware-orangepi](http://github.com/orangepi-xunlong/firmware)|dc163b0ed2e0272d9ee31977a0e0a04884f0ae61|Sept 28, 2026
Ports|[nukem2](https://github.com/lethal-guitar/RigelEngine.git)|30afeff8f0b105eac77ee0a2fbd54b06e1a49b60|Sept 28, 2026
Ports|[raptorcots](http://github.com/skynettx/raptor)|746c35a256bfa2afc6732c7923be9e2e777d6bf0|Sept 28, 2026
Kodi|[kodi-audiodecoder-openmpt](http://github.com/xbmc/audiodecoder.openmpt)|22.0.4-Piers|Sept 27, 2026
Emulators|[libretro-melonds-ds](http://github.com/JesseTG/melonds-ds)|f394adbacb5722ee97c1b37c8064da9a25818310|Sept 27, 2026
Emulators|[retrocrisis](https://github.com/RetroCrisis/Retro-Crisis-GDV-NTSC/releases)|20260927|Sept 27, 2026
Emulators|[libretro-mu](http://github.com/SquirrelJME/Mu)|afaeb157b8ba38a4a9bdf426ba663f7efb2cc6f8|Sept 26, 2026
Emulators|[batocera-bezel](http://github.com/batocera-linux/batocera-bezel)|96c8f8650ff8c8d324c611621643751c1226de68|Sept 25, 2026
Emulators|[libretro-holani](http://github.com/LLeny/holani-retro)|d0d79b4928e3d32695294142784c033ce7aeda9b|Sept 25, 2026
Audio|[chromebook-ucm-conf](http://github.com/WeirdTreeThing/alsa-ucm-conf-cros)|0.9|Sept 24, 2026
Wine|[winetricks](http://github.com/Winetricks/winetricks)|cee3f9a8dccb085f0a432dfa27fc5a20064f2700|Sept 23, 2026
Python|[python-lazy-loader](https://files.pythonhosted.org/packages/19/8c/0f2ff2a8b7513e68871a74740c17a504b0488c679b379e6445ebb7bd78dc)|0.6|Sept 21, 2026
Emulators|[libretro-arduous](https://github.com/libretro/arduous.git)|831b83e67ad46e8c86b8165649ff81bc6fc6c157|Sept 20, 2026
Emulators|[libretro-craft](http://github.com/libretro/Craft)|f30e7b4b1d1406c750a504583adf0cc88449a699|Sept 20, 2026
Emulators|[libretro-desmume](http://github.com/libretro/desmume)|95b4d798731caa809125b6c3c11d17cc332ff6ef|Sept 20, 2026
Audio|[zmusic](http://github.com/UZDoom/ZMusic)|dac711d23db9b3a69ceaabbf4ba34a5c6a651cd8|Sept 18, 2026
Emulators|[mupen64plus-gliden64](http://github.com/gonetz/GLideN64)|a04081ad6a966a9413bea63a55f502e0dc98bb18|Sept 14, 2026
Emulators|[libretro-mojozork](http://github.com/icculus/mojozork)|ff7e00742a00acec8e175ddefb97520fb270df2d|Sept 14, 2026
Engines|[ikemen](http://github.com/ikemen-engine/Ikemen-GO)|v1.0.0|Sept 11, 2026
Libraries|[dsp56300](http://github.com/xemu-project/dsp56300)|v1.0.0|Sept 11, 2026
Emulators|[libretro-jollycv](http://github.com/libretro/jollycv)|2790d59c7194d29e83f8603ffd7e9da17f11575e|Sept 11, 2026
Engines|[libpupdmd](http://github.com/PPUC/libpupdmd)|64f98eab4713d6c20e11dc552a3147e6de90635d|Sept 09, 2026
Engines|[solarus-engine](http://gitlab.com/solarus-games/solarus)|v2.1.4|Sept 08, 2026
Engines|[libmysofa](http://github.com/hoene/libmysofa)|648eed03472e6720a1ea45d1a1f86c4efb569ff9|Sept 08, 2026
Emulators|[libretro-uae4arm](http://github.com/chips-fr/uae4arm-rpi)|fc1cb90afd6b5c6d9bb933d111c4c99c90f37688|Sept 06, 2026
Emulators|[libretro-pc98](http://github.com/AZO234/NP2kai)|5939e0c6d5985c4c08fc70f289a83290e5d3e6f7|Sept 05, 2026
Emulators|[libretro-beetle-pcfx](http://github.com/libretro/beetle-pcfx-libretro)|c1650bad5fbdcc3c3ccd45e29e3983e1ccf16cff|Sept 04, 2026
Emulators|[libretro-bk](http://github.com/libretro/bk-emulator)|92042a753289cedf05e7e6bd8e75849f83e48966|Sept 04, 2026
Emulators|[libretro-dinothawr](http://github.com/libretro/Dinothawr)|62d3e1ecf85f0feea01cad6809a80303a87e8a28|Sept 03, 2026
Desktop|[wlrctl](https://git.sr.ht/~brocellous/wlrctl/archive)|c6bc60820bb8786c7509e651bcae9393a738f180|Sept 02, 2026
Emulators|[pcsx2x6-patches](http://github.com/PS2Homebrew-arcade/pcsx2x6_patches)|940ecc4c2e7ee3bc6a7a9ca55be576775871b5fe|Sept 01, 2026
Ports|[openjazz](http://github.com/AlisterT/openjazz)|a1626f4edd4a7af72c54103021790c56d8ecfced|Sept 01, 2026
Utils|[winbtrfs](https://github.com/maharmstone/btrfs/releases)|v1.10|Sept 01, 2026
Emulators|[libretro-superbroswar](https://github.com/libretro/superbroswar-libretro.git)|7f94e03163e1641ecd2a5703eb9ca7e1312b5e8d|Sept 01, 2026
Emulators|[redream](https://redream.io/download)|1.5.0-1240-gc41f7f2|Aug 31, 2026
Emulators|[hypseus-singe](http://github.com/DirtBagXon/hypseus-singe)|a16e2521ee3233ef20c44e562008c47f4b4293df|Aug 30, 2026
Emulators|[simcoupe](http://github.com/simonowen/simcoupe)|1f966036543991c05022ce4f95cfbfbb0014b187|Aug 30, 2026
Utils|[re2c](http://github.com/skvadrik/re2c)|4.6|Aug 29, 2026
Ports|[uzdoom](http://github.com/UZDoom/UZDoom)|b3a66d026a193af8dd149fa5029240a3f4ab3339|Aug 29, 2026
Emulators|[libretro-gong](http://github.com/libretro/gong)|69ef0b69dc542af4c1cf2efcc451dd6c378281b6|Aug 23, 2026
Emulators|[libretro-mesens](http://github.com/libretro/Mesen-S)|9e4fdeb9b336470bc96beb8765b2e79c86a2da1e|Aug 23, 2026
Emulators|[libretro-supafaust](http://github.com/libretro/supafaust)|642d1d1b6684aa7e306a02a89885f3f5456a5157|Aug 23, 2026
Emulators|[libretro-tgbdual](http://github.com/libretro/tgbdual-libretro)|0392c9c469e653205e471114c7949c07c83bfce9|Aug 23, 2026
Emulators|[libretro-uzem](http://github.com/libretro/libretro-uzem)|d991ee94547c8294abc1c4cb73d63116aa58b5bc|Aug 23, 2026
Emulators|[libretro-vemulator](http://github.com/libretro/vemulator-libretro)|27a062f6ae532e5028e4fb54f523cc689e78146a|Aug 23, 2026
Utils|[evsieve](http://github.com/KarsMulder/evsieve)|22e8354465312b64ed002c1eec92da0bede74ae3|Aug 22, 2026
Emulators|[libretro-nxengine](http://github.com/libretro/nxengine-libretro)|fd1c0686f8b4c0aea9b5addbc077e3ad7da23bb7|Aug 22, 2026
Emulators|[libretro-prosystem](http://github.com/libretro/prosystem-libretro)|8a88014287c7a01cd568067e5a557d0a2b2a051f|Aug 22, 2026
Emulators|[libretro-ecwolf](http://github.com/libretro/ecwolf)|0cccd9a85d7ffa33fb695691a8a5db246606518c|Aug 20, 2026
Emulators|[libretro-2048](http://github.com/libretro/libretro-2048)|39333f7b13dc4daea7c151d9c38d22b961246343|Aug 19, 2026
Hardware|[ryzen-smu](http://github.com/amkillam/ryzen_smu)|d2983668300dd2a598e5a7dc40e71ce0678cc270|Aug 15, 2026
Ports|[sonic3-air](http://github.com/Eukaryot/sonic3air)|v26.08.15.0-test|Aug 15, 2026
Emulators|[libretro-vaporspec](https://github.com/minkcv/vm.git)|11f63848a592644722ea1240b4b96785db9b009f|Aug 15, 2026
Python|[python-adafruit-circuitpython-pixelbuf](https://files.pythonhosted.org/packages/55/96/cffcc48ccf8132491e8c6acddc54fd88e6be7bd449ce5aa9fbddcd8af451)|2.1.0|Aug 14, 2026
Firmwares|[hexagonrpc](http://github.com/linux-msm/hexagonrpc)|v0.5.0|Aug 13, 2026
Hardware|[dmd-play-rust](http://github.com/batocera-linux/dmd-play-rust)|08fb0019955d2ca995327897480227a0154e95d5|Aug 13, 2026
Wine|[wine-mono](https://github.com/wine-mono/wine-mono/releases)|wine-mono-11.3.0|Aug 13, 2026
Gpu|[rockchip-mpp](http://github.com/rockchip-linux/mpp)|1.1.0|Aug 11, 2026
Libraries|[semver](http://github.com/Neargye/semver)|v1.0.1|Aug 09, 2026
Utils|[x86-64-level](http://github.com/HenrikBengtsson/x86-64-level)|0.3.0|Aug 09, 2026
Emulators|[mame-history](https://www.arcade-history.com/dats)|289|Aug 07, 2026
Emulators|[libretro-kronos](http://github.com/FCare/kronos)|e21fe2f983165eb80800d1916d59234680ebaa45|Aug 07, 2026
Ports|[vkquake2](http://github.com/kondrak/vkQuake2)|1.5.10|Aug 04, 2026
Emulators|[mame](https://github.com/Hancock33/batocera-mame-builds/releases)|mame0289|Jul 31, 2026
Emulators|[libretro-mame](https://github.com/Hancock33/batocera-mame-builds/releases)|mame0289|Jul 31, 2026
Emulators|[libretro-pokemini](http://github.com/libretro/PokeMini)|132111b76343559860532a1ccc094f93f1ed5650|Jul 31, 2026
Sources|[mame-src](http://github.com/mamedev/mame)|mame0289|Jul 30, 2026
Firmwares|[broadcom-bt-firmware](http://github.com/winterheart/broadcom-bt-firmware)|v12.0.1.1105_p5|Jul 29, 2026
Emulators|[libretro-genesisplusgx-wide](http://github.com/libretro/Genesis-Plus-GX-Wide)|b7ad005431f5f0b55e559f6d598d1ed2479bf13b|Jul 28, 2026
Emulators|[libretro-xrick](http://github.com/libretro/xrick-libretro)|fcfde3623a04b4e986548e06d46630fcd0bd1e18|Jul 28, 2026
Emulators|[libretro-jumpnbump](http://github.com/libretro/jumpnbump-libretro)|2cc840155ce4bf42b2e9e0ef3854b32d534e607e|Jul 27, 2026
Emulators|[libretro-tamalibretro](https://github.com/celerizer/tamalibretro.git)|ea8dd612eaab375a04f976149dc693cb5d208b27|Jul 27, 2026
Emulators|[libretro-jaxe](https://github.com/kurtjd/jaxe.git)|c767afd785e01a15bcd575a2d93b737add82b675|Jul 24, 2026
Libraries|[rapidyaml](https://github.com/biojppm/rapidyaml/releases)|v0.16.0|Jul 22, 2026
Emulators|[libretro-ep128emu-core](http://github.com/libretro/ep128emu-core)|6af5d03de220e6effcd0ffcd99e0fb8e8c77cc9e|Jul 22, 2026
Emulators|[libretro-reminiscence](http://github.com/libretro/REminiscence)|e6c0b0039258004f8bc377ddb88c0e931db131ce|Jul 21, 2026
Gpu|[nv-codec-headers](http://github.com/FFmpeg/nv-codec-headers)|n13.1.15.0|Jul 14, 2026
Utils|[fake-hwclock](https://git.einval.com/git/fake-hwclock.git)|v0.15|Jul 12, 2026
Libraries|[miniz](http://github.com/richgel999/miniz)|3.1.2|Jul 01, 2026
Engines|[libspatialaudio](http://github.com/videolan/libspatialaudio)|d149ed9744fd399b835c6f2920511f8cbcfce5ea|Jul 01, 2026
Ports|[sonicnexus](http://github.com/RSDKModding/RSDKv2-Decompilation)|cc411106137dca8d3936c709d6a1875aa788fd9c|Jul 01, 2026
Hardware|[deskpipro-case](http://github.com/DeskPi-Team/deskpi)|1bdde078c395478f75737775104babe542f44e7d|Jun 30, 2026
Utils|[tvtextviewer](https://github.com/lethal-guitar/TvTextViewer.git)|2e961201e2d5fa73be8b5f82977038f3fd22dbba|Jun 28, 2026
Emulators|[libretro-noods](http://github.com/jonian/libretro-noods)|9a2665306927ede64f4b5c109df79f4015607dbc|Jun 28, 2026
Audio|[libldac](https://github.com/EHfive/ldacBT.git)|v2.0.2.6|Jun 27, 2026
Boot|[batocera-shim-signed-efi-helpers-ia32](https://snapshot.debian.org/archive/debian/20260627T023159Z/pool/main/s/shim-helpers-i386-signed)|1+16.1+2~deb12u1|Jun 27, 2026
Boot|[batocera-shim-signed-efi-ia32](https://snapshot.debian.org/archive/debian/20260627T023159Z/pool/main/s/shim-signed)|1.51~1+deb12u1+16.1-2~deb12u1|Jun 27, 2026
Boot|[batocera-shim-signed-efi-x64](https://snapshot.debian.org/archive/debian/20260627T023159Z/pool/main/s/shim-signed)|1.51~1+deb12u1+16.1-2~deb12u1|Jun 27, 2026
Ports|[vkquake3](http://github.com/suijingfeng/vkQuake3)|650bd625eb725446279c6176804b554e2e1c98f3|Jun 14, 2026
Emulators|[libretro-beetle-ngp](http://github.com/libretro/beetle-ngp-libretro)|a50d5ac288a81f2104ddf43195a4efdd15c72227|Jun 14, 2026
Emulators|[libretro-fake08](https://github.com/jtothebell/fake-08.git)|814991a2571ad3970e386cef48f3b148aa1c27b9|Jun 13, 2026
Hardware|[dmd-simulator](http://github.com/batocera-linux/dmd-simulator)|d8f2e29693e2f9d3d048bf8fd6b241e58d115fa0|Jun 09, 2026
Ports|[dhewm3](http://github.com/dhewm/dhewm3)|1.5.5|Jun 08, 2026
Ports|[bloodmod](http://github.com/dhewm/dhewm3-sdk)|67bc24c623232efd947f9005026f7ac6dabc62d9|Jun 07, 2026
Ports|[cdoom](http://github.com/dhewm/dhewm3-sdk)|60f24e4fe4bf758fe92010654f633572fcbcec9d|Jun 07, 2026
Ports|[d3le](http://github.com/dhewm/dhewm3-sdk)|b6a499a246496429091b91495792d488ea6e2b60|Jun 07, 2026
Ports|[dentonmod](http://github.com/dhewm/dhewm3-sdk)|9342a53e63e2b281735241f4bff67bcd7612a7b5|Jun 07, 2026
Ports|[desolated](http://github.com/dhewm/dhewm3-sdk)|e5501815ca7181b52432c4620dcd48ed2fa62402|Jun 07, 2026
Ports|[eldoom](http://github.com/dhewm/dhewm3-sdk)|e6461952e6d2dc882ad06d365ec78c7c0eebcce4|Jun 07, 2026
Ports|[eoc](http://github.com/dhewm/dhewm3-sdk)|d97448a28c6234e060dd75a158b4357fa5801b8a|Jun 07, 2026
Ports|[fitz](http://github.com/dhewm/dhewm3-sdk)|81ca7a947a3a4996094be25a3be2f3a25a62c34b|Jun 07, 2026
Ports|[grimm](http://github.com/dhewm/dhewm3-sdk)|34cb764c9e618c3073ed645ac71666559334bb17|Jun 07, 2026
Ports|[hardcorps](http://github.com/dhewm/dhewm3-sdk)|b767e8cf42428e9aa32817cc4456f5bfe8ed8262|Jun 07, 2026
Ports|[perfected](http://github.com/dhewm/dhewm3-sdk)|0976ee154cf62d9fb01a5b8456020acf32ff92ac|Jun 07, 2026
Ports|[realgibs](http://github.com/dhewm/dhewm3-sdk)|83e0a5b96cba2fa36a22b8930245e482d4c36902|Jun 07, 2026
Ports|[rivensin](http://github.com/dhewm/dhewm3-sdk)|a4dfc7ca5f338df50eac83806e123f88121d58a5|Jun 07, 2026
Ports|[sikkmod](http://github.com/dhewm/dhewm3-sdk)|8dd804c33eed764ef96887dd7f1f42f64eebd7f8|Jun 07, 2026
Streaming|[xbox-xcloud-client](https://github.com/unknownskl/greenlight/releases)|v2.4.2|Jun 05, 2026
Network|[rk915](http://github.com/ImanolBarba/rk915)|bf237144d8fde7dffaef1777350b23d5d40d0920|Jun 04, 2026
Emulators|[libretro-watara](http://github.com/libretro/potator)|227c5f6f3ce74d32e9002ce24c1420288559a860|Jun 04, 2026
Hardware|[keros-leds](http://github.com/ImanolBarba/keros-leds)|2f66450cad94ff435dc2ce5185ff16f9ca31f5d2|Jun 03, 2026
Python|[python-pyftdi](http://github.com/eblot/pyftdi)|25d77b02960dd42c018ac7c463b6a5500b95b5b6|Jun 02, 2026
Ports|[tekwar](https://github.com/jonof/jftekwar.git)|20260603|Jun 01, 2026
Ports|[bstone](http://github.com/bibendovsky/bstone)|v1.3.4|May 27, 2026
Python|[pysdl2](http://github.com/py-sdl/py-sdl2)|4aebd3aa6f8d2500c862524ea6253d7f601cd4bd|May 27, 2026
Boot|[batocera-initramfs](https://www.busybox.net/downloads)|1.38.0|May 13, 2026
Hardware|[ryzenadj](http://github.com/FlyGoat/RyzenAdj)|v0.19.0|May 13, 2026
Emulators|[bigpemu](https://www.richwhitehouse.com/jaguar/builds)|v1221|May 10, 2026
Emulators|[nanoboyadvance](http://github.com/nba-emu/NanoBoyAdvance)|v1.8.3|May 10, 2026
Utils|[mergerfs](http://github.com/trapexit/mergerfs)|2.42.0|May 08, 2026
Boot|[uboot-odroid-xu4](http://github.com/hardkernel/u-boot)|7d5876d36f4120034f1902b12d6799b147bec884|Apr 30, 2026
Python|[python-adafruit-circuitpython-busdevice](https://files.pythonhosted.org/packages/40/c0/f789bfc16d2e7eed23171f264b961ceb25314ba92d733be5bd47a4ecb23e)|5.2.17|Apr 23, 2026
Python|[python-adafruit-circuitpython-neopixel-spi](https://files.pythonhosted.org/packages/c9/77/b653bcdb0b82c1bf1534cbe68496718ec69eafb03c83a46bd1b21dd5bd09)|1.0.16|Apr 23, 2026
Python|[python-adafruit-circuitpython-ws2801](https://files.pythonhosted.org/packages/cb/ab/80cbbac94c6eca8cfd3603da8550ca09f248762d4e25a6c0adfdee5079f2)|1.0.6|Apr 23, 2026
Emulators|[libretro-beetle-lynx](http://github.com/libretro/beetle-lynx-libretro)|fcdefcfb3c11d6d2e71be076a5d3df2e88ab73ed|Apr 20, 2026
Emulators|[libretro-freechaf](https://github.com/libretro/FreeChaF.git)|76c7a84f1f7e80f3e6f2bba96fe100cb24e99124|Apr 20, 2026
Emulators|[libretro-handy](http://github.com/libretro/libretro-handy)|bc55d462f0b2d6b073ea93dc552ebd73cec60fd1|Apr 20, 2026
Emulators|[libretro-minivmac](https://github.com/libretro/libretro-minivmac)|babdf7b53d361a7225858b68a8a64efe8b06f5e5|Apr 20, 2026
Emulators|[common-shaders](http://github.com/libretro/common-shaders)|9c0d839a19651dffc9898da7673574a20fb39415|Apr 11, 2026
Emulators|[libretro-bennugd](http://github.com/diekleinekuh/BennuGD_libretro)|5fba764ac709545d4b0d3b28deff2ec0c7d1a91b|Apr 07, 2026
Desktop|[gtk-layer-shell](http://github.com/wmww/gtk-layer-shell)|v0.10.1|Apr 04, 2026
Emulators|[libretro-genesisplusgx-expanded](http://github.com/RapidEdwin08/Genesis-Plus-GX-Expanded-Rom-Size)|181e8f93440b11d26e305eb42198fdfae3c8d237|Mar 30, 2026
Ports|[abuse](http://github.com/apancik/Abuse_2025)|48bc0d079116c6429989bcf88595ef20c5c1b80f|Mar 25, 2026
Utils|[od-commander](http://github.com/jwty/tv-commander)|1ca465f7cd5e080d13a8906fdfc45eb543ea255c|Mar 24, 2026
Core|[batocera-notice](http://github.com/batocera-linux/batocera-notice)|d8877e6282868d30e1c2d70c28ec1d1e2491d5b7|Mar 17, 2026
Boot|[uboot-amlogic-s4t7](http://github.com/khadas/u-boot)|a7b06ca0498f2da0faf14e75148b5075c84d7381|Mar 06, 2026
Libraries|[liblgpio](http://github.com/joan2937/lg)|bcccd782eceedc5b278b3056ea81d5fbbb89c489|Feb 24, 2026
Controllers|[gamecon_gpio_rpi](http://github.com/marqs85/gamecon_gpio_rpi)|2c38827e1cabc7b221cd525c6a38bf20295dc97b|Feb 24, 2026
Ports|[opentyrian2000](http://github.com/KScl/opentyrian2000)|aad5aca01af139c0b089237c38ef765f7a84355d|Feb 22, 2026
Looks|[lightgun-controllers-art](http://github.com/batocera-linux/lightgun-controllers-art)|04dd1e9554ac45ce3e2afadc32d9bc2cb1203233|Feb 16, 2026
Core|[batocera-controller-overlays](http://github.com/hancock33/batocera-controller-overlays)|448f87fc0ec9825df13c1e0d4721b741aa5c32aa|Feb 12, 2026
Utils|[batocera-pygame](http://github.com/lbrpdx/retrotrivia)|879a88badc15725f52074de1c4de23cfd8906a32|Feb 12, 2026
Hardware|[ayaneo-platform](http://github.com/ShadowBlip/ayaneo-platform)|v0.3.5|Feb 09, 2026
Desktop|[picom](http://github.com/yshui/picom)|v13|Feb 07, 2026
Libraries|[sf_rpi_status](http://github.com/sunfounder/sf_rpi_status)|1.1.8|Feb 06, 2026
Controllers|[guncon](http://github.com/Redemp/guncon2)|62b2bd266cebf1c3582695e6aed2d34cb6900091|Jan 19, 2026
Ports|[serioussam](http://github.com/tx00100xt/SeriousSamClassic-VK)|510d36f901cbe883c56b155b53717e4efdeb6522|Jan 14, 2026
Ports|[hurrican](https://github.com/HurricanGame/Hurrican.git)|0d91d1f2d40f38d21e7f41afc01369ee55649fb6|Dec 31, 2025
Looks|[hypseus-singe-bezels](http://github.com/Tovarichtch/hypseus_singe_daphne_bezels)|8a9734de377bf74ba720661917751bffac856f5d|Dec 25, 2025
Ports|[hcl](http://github.com/ptitSeb/hydracastlelabyrinth)|v0.1.0|Dec 18, 2025
Emulators|[demul]()|demul_251220|Dec 11, 2025 (v0.7 BUILD 251220)
Wine|[rtkit](https://gitlab.freedesktop.org/pipewire/rtkit/-/archive/)|v0.14|Dec 11, 2025
Boot|[uboot-rk3326](http://github.com/ROCKNIX/hardkernel-uboot)|2492a3e467e332e2350d987234ce6123700b3392|Dec 05, 2025
Emulators|[libretro-bsnes-hd](http://github.com/DerKoun/bsnes-hd)|fc26b25ea236f0f877f0265d2a2c37dfd93dfde9|Dec 05, 2025
Audio|[libportmidi](http://github.com/PortMidi/portmidi)|v2.0.8|Dec 02, 2025
Emulators|[x16emu](http://github.com/X16Community/x16-emulator)|r49|Nov 19, 2025
Utils|[pacman](https://gitlab.archlinux.org/pacman/pacman.git)|v7.1.0|Nov 01, 2025
Controllers|[dolphinCrosshairsPack](http://github.com/ProfgLX/Dolphin-Lightguns-Accuracy-Inis)|e5a6dce4b6e12b0659381d56dfabe2d478dd25b1|Oct 21, 2025
Ports|[stk](https://github.com/supertuxkart/stk-code/releases)|1.5|Oct 20, 2025
Desktop|[wf-recorder](http://github.com/ammen99/wf-recorder)|v0.6.0|Oct 17, 2025
Boot|[uboot-visionfive2](https://github.com/starfive-tech/VisionFive2/releases)|6.0.0|Oct 16, 2025
Utils|[ntfs-plus](http://github.com/ntfsprogs-plus/ntfsprogs-plus)|1.0.0|Oct 16, 2025
Hardware|[picade](http://github.com/pimoroni/picade-hat)|f97c2ac7211c8d9ff866b22a82c3b2ae6d01e0df|Sept 08, 2025
Ports|[awgl](http://github.com/M-HT/rawgl)|087860aee3ec7b85a86004378e2edc6fd5092741|Aug 10, 2025
Ports|[openmohaa](http://github.com/openmoh/openmohaa)|v0.82.1|Aug 03, 2025
Desktop|[grim](https://gitlab.freedesktop.org/emersion/grim/-/releases/v)|1.5.0|Jul 06, 2025
Utils|[wsdd](http://github.com/christgau/wsdd)|v0.9|Jun 01, 2025
Controllers|[new-lg4ff](http://github.com/berarma/new-lg4ff)|2092db19f7b40854e0427a1b2e39eda9f8d0c3cd|May 28, 2025
Desktop|[touchegg](http://github.com/JoseExposito/touchegg)|2.0.18|May 24, 2025
Libraries|[mono-bin](https://github.com/Hancock33/batocera-mono/releases)|6.14.1|May 02, 2025
Sources|[mono-src](https://dl.winehq.org/mono/sources/mono)|6.14.1|Apr 29, 2025
Audio|[libfreeaptx](http://github.com/regularhunter/libfreeaptx)|0.2.2|Mar 05, 2025
Libraries|[nv2a-vsh-cpu](http://github.com/xemu-project/nv2a_vsh_cpu)|1115255708c10c4841b65dcd2223262e7a316598|Mar 03, 2025
Controllers|[hid-t150](http://github.com/scarburato/t150_driver)|f7ecb30c65ee5f7870e921bc0a2354df8e1e8100|Feb 25, 2025
Libraries|[zydis](http://github.com/zyantific/zydis)|v4.1.1|Feb 16, 2025
Libraries|[zycore-c](http://github.com/zyantific/zycore-c)|v1.5.2|Feb 09, 2025
Utils|[innoextract](http://github.com/dscharrer/innoextract)|6e9e34ed0876014fdb46e684103ef8c3605e382e|Feb 06, 2025
Looks|[nanum-font](http://github.com/bulzipke/nanum-font)|2385eb085e4bf326590a2db6d4514e8477d9922f|Feb 02, 2025
Ports|[srb2](http://github.com/STJr/SRB2)|SRB2_release_2.2.15|Jan 26, 2025
Ports|[fallout1-ce](http://github.com/alexbatalov/fallout1-ce)|0609bcfd0ec40ff0571d0f57fab2821eb461dc8b|Jan 15, 2025
Ports|[prototype](http://github.com/ptitSeb/prototype)|80a045a3a3796c3d7506d2e6fdeada5ec3eedf73|Jan 11, 2025
Ports|[blues](http://github.com/twojstaryzdomu/blues)|a12e0a8cc4b3a8ce9d9f411592037b1ee27fc751|Dec 28, 2024
Ports|[sm64port](http://github.com/sm64pc/sm64ex)|d7ca2c04364a6dd0dac58b47151e04e26887e6f0|Dec 17, 2024
Libraries|[libsfdo](http://github.com/jlindgren90/libsfdo)|v0.1.3|Sept 17, 2024
Hardware|[ayn-platform](http://github.com/ShadowBlip/ayn-platform)|9813128ddac097f8e11a92d64b33de7b70154989|Sept 16, 2024
Audio|[ossp](http://github.com/OpenMandrivaSoftware/ossp)|v1.3.3|Aug 31, 2024
Ports|[spacecadetpinball](http://github.com/k4zmu2a/SpaceCadetPinball)|cb9b7b886244a27773f66b0b19fdc2998392565e|Aug 21, 2024
Utils|[xxd](http://github.com/ckormanyos/xxd)|v1.2|Aug 06, 2024
Hardware|[pironman](http://github.com/sunfounder/pironman)|997c361ed71fff859d832e171f63180fbbb4e314|Jul 24, 2024
Python|[python-smbus3](https://files.pythonhosted.org/packages/75/39/4b7fe2b7cfb42a39e5bb4ef2970a3befc0febbf2b5b8ef85fac04ca6dcb3)|0.5.5|Jun 29, 2024
Engines|[cargs](http://github.com/likle/cargs)|v1.2.0|Jun 19, 2024
Ports|[iortcw](http://github.com/iortcw/iortcw)|438e7d413b5f7277187c35b032eb0ef9093ae778|May 26, 2024
Audio|[swh-plugins](http://github.com/swh/ladspa)|0f54d2430febb4d5f02d13132dd91d7345e080b5|May 24, 2024
Firmwares|[extralinuxfirmwares](http://github.com/batocera-linux/extralinuxfirmwares)|e9c1d95f2d707ddd7bb0ef9e4711914de3cb60c2|May 10, 2024
Ports|[srb2kart](http://github.com/STJr/Kart-Public)|44b4a6852858eebba5f9f50da2ac9f4b2889ad1a|Mar 31, 2024
Python|[python-lgpio](https://files.pythonhosted.org/packages/56/33/26ec2e8049eaa2f077bf23a12dc61ca559fbfa7bea0516bf263d657ae275)|0.2.2.0|Mar 29, 2024
Controllers|[sinden-guns](https://www.sindenlightgun.com/software)|1.09|Mar 20, 2024
Utils-host|[xa](https://www.floodgap.com/retrotech/xa/dists)|2.4.1|Mar 05, 2024
Hardware|[dockerpi-powerboard](http://github.com/geeekpi/dockerpi)|1e268b076bfb2bba0de053c780474239f4f88245|Feb 28, 2024
Controllers|[xwiimote](http://github.com/xwiimote/xwiimote)|4df713d9037d814cc0c64197f69e5c78d55caaf1|Feb 28, 2024
Engines|[sockpp](http://github.com/fpagliughi/sockpp)|v1.0.0|Dec 17, 2023
Emulators|[libretro-sameduck](http://github.com/LIJI32/SameBoy)|5619abdb01cee6bedb47599cdb5532c318443b52|Dec 10, 2023
Ports|[hode](http://github.com/usineur/hode)|59f3c466923c6b8d49e29176ff697a91165e7efc|Dec 08, 2023
Boot|[batocera-syslinux-efi](binaries)|6.04.pre2.r11.gbf6db5b4-2|Nov 29, 2023
Controllers|[sinden-guns-libs](http://github.com/batocera-linux/batocera-sinden-bundles)|a18005ab0ce07d0d18f8575ba21162c58fbd2520|Sept 18, 2023
Controllers|[guncon3](http://github.com/pcnimdock/guncon3_dkms)|0dfe0feaa2afc37a8a70f6cd0f6c803ee4d89f40|Mar 22, 2023
Emulators|[libretro-zc250x](https://github.com/netux79/zc250x-libretro.git)|cfe8da6aa8714f2a77dba81026a5a5560bc70ad6|Jan 25, 2023
Gpu|[mali-G610](http://github.com/JeffyCN/mirrors)|309268f7a34ca0bba0ab94a0b09feb0191c77fb8|Nov 21, 2022
Libraries|[libcapsimage](http://github.com/simonowen/capsimage)|502015b6e117e7c52fd143025856f9b5b242b6d6|Sept 01, 2022
Gpu|[mali-mp400-gbm](http://github.com/caesar-github/libmali)|8f46cc7b9777975f40323b0971f3483fa2aefcd3|Aug 16, 2022
Ports|[openclaw](http://github.com/pjasicek/OpenClaw)|5ee5740ca98377c76b13b50c84f610b0066a4717|Jul 13, 2022
Utils|[make-dynpart-mappings](https://gitlab.com/flamingradian/make-dynpart-mappings/-/archive/)|10.2.4|Jun 10, 2022
Hardware|[roshambo-case](http://github.com/mrfixit2001/Rock64-R64.GPIO)|986a7db7a6ffcbd3a78e65f1669cfe7dd81e9fa7|Apr 30, 2022
Emulators|[libretro-zc210](https://github.com/netux79/zc210-libretro.git)|b6426da40b074245fda097fd345fa7c9cdbf152a|Apr 26, 2022
Firmwares|[firmware-radxa-rkwifibt](http://github.com/JeffyCN/mirrors)|421b7dd8f3c67f66910710838a0be03f3575a3c9|Mar 10, 2022
Python|[python-nfcpy](http://github.com/nfcpy/nfcpy)|v1.0.4|Mar 10, 2022
Firmwares|[wave511-firmware](https://github.com/starfive-tech/buildroot/raw/)|7dd07bb55ed4f4f1507b4f2d0b1e95d39d94c0f2|Feb 17, 2022
Utils|[l3afpad](http://github.com/stevenhoneyman/l3afpad)|16f22222116b78b7f6a6fd83289937cdaabed624|Feb 14, 2022
Controllers|[uinput-joystick](http://github.com/shantigilbert/uinput_joystick)|bea7d56f4947b547db2b827640bc9966fe770f84|Feb 11, 2022
Ports|[cannonball](http://github.com/djyt/cannonball)|27493ebf62be3498dff93ed6a45e8e2db819bae1|Jan 30, 2022
Looks|[noto-cjk-fonts](https://github.com/notofonts/noto-cjk/releases)|Sans2.004|Jan 27, 2022
Boot|[uboot-ps7000](http://github.com/rk3128-cfw/caesar-u-boot)|e2c76fb6b0f89c5385273b3a83fbd2ce16903396|Sept 16, 2021
Boot|[uboot-powkiddy-a13](http://github.com/alpgarcia/caesar-u-boot)|powkiddy-a13|Sept 13, 2021
Boot|[uboot-ps5000](http://github.com/rk3128-cfw/caesar-u-boot)|e2c76fb6b0f89c5385273b3a83fbd2ce16903396|Sept 13, 2021
Controllers|[wii-u-gc-adapter](http://github.com/ToadKing/wii-u-gc-adapter)|fa098efa7f6b34f8cd82e2c249c81c629901976c|Sept 06, 2021
Libraries|[pigpio-rpi](http://github.com/joan2937/pigpio)|v79|Mar 02, 2021
Emulators|[gsplus](http://github.com/applemu/gsplus)|dc1835d62bb485f69faf3fd50a2550629393ee38|Jan 14, 2021
Ports|[f2bgl](http://github.com/cyxx/f2bgl)|0b84f41c7cc13a41f5a1832549485b814a52070d|Oct 18, 2020
Python|[python-binho-host-adapter](https://files.pythonhosted.org/packages/68/36/29b7b896e83e195fac6d64ccff95c0f24a18ee86e7437a22e60e0331d90a)|0.1.6|Jun 04, 2020
Boot|[rockpro64-blobs](http://github.com/batocera-linux/rockpro64-blobs)|2.0|Mar 03, 2020
Emulators|[dosbox](http://github.com/duganchen/dosbox)|e6b88ad03202d1f74e329f54f213d3b070bd6202|Jan 11, 2020
Ports|[bermuda](http://github.com/cyxx/bermuda)|cf6bdb68d53a1618967da565a44c931b15daf791|Dec 29, 2019
Desktop|[unclutter](https://github.com/batocera-linux/unclutter-xfixes/archive/refs/tags)|v1.5-batocera|Aug 13, 2019
Python|[python-ndeflib](http://github.com/nfcpy/ndeflib)|v0.3.3|May 27, 2019
Python|[python-pydes](http://github.com/twhiteman/pyDes)|e988a5ffc9abb8010fc75dba54904d1c5dbe83db|Jan 08, 2019
Utils-host|[aml-dtbtools](http://github.com/Wilhansen/aml-dtbtools)|b2ca13ce06627d4e38b3fce56d7aadf077b7bc7d|Jul 31, 2017
Hardware|[element14-pi-desktop](http://github.com/pi-desktop/deb-make)|v1.1.0|Jul 20, 2017
Firmwares|[firmware-esp8089](http://github.com/jwrdegoede/esp8089)|38cb0c10d70754392932a52d9335a29eed9c3b94|May 24, 2016
Controllers|[qtsixa](http://github.com/batocera-linux/qtsixa)|eec727030f341cf543a56bd9aeb821ea901bca64|May 01, 2016
Controllers|[qtsixa-shanwan](http://github.com/batocera-linux/qtsixa)|f01193703070a0d0f5db582bb0a6fe8c21ebf517|May 01, 2016
Network|[broadcom-wl](https://docs.broadcom.com/docs-and-downloads/docs/linux_sta)|6_30_223_271|Sept 18, 2015
Utils|[evmapy](http://github.com/kempniu/evmapy)|bd65338c236cd30b4f2d7835733ea5d6b108b75d|Jul 09, 2015
Utils|[pm-utils](https://pm-utils.freedesktop.org/releases)|1.4.1|Jul 04, 2010
Firmwares|[sky1-firmware](http://github.com/Sky1-Linux/sky1-firmware)|dd81690747ddb092bcc2a221daa0f8f679ee4bc4|N/A
