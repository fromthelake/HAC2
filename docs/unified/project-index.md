# Unified Project Index

This is the living index for the GPLv3 Halo CE 2026 Suite research branch. It
records what each project does before code is merged, replaced, composed, or
dropped.

## HAC2 2026 Baseline

- Source: `external/hac2-baseline`
- Pin: `fb13bfdc7d40f1461c4b31025140cd3fd269a15b`
- License: MIT, preserved under `LICENSES/HAC2-MIT.txt`
- Build: CMake 3.25, VS 2022 Build Tools, Win32/x86
- Runtime layout: `hac.dll` in Halo CE root, `controls/loader.dll`
- Loader: local-only HAC loader, no runtime HTTP self-update
- Current maintained features:
  - VS Code/CMake release workflow
  - release staging/ZIP/checksums/installer script
  - Optic medals, Lua scripting, visuals, miniaudio MP3 playback
  - map downloading and reconnect flow
  - bookmarks, queue, Alt+number join
  - sightjacker, timers, HUD/FOV/widescreen work
  - custom chat path and MSXML4/chat documentation
  - server text sanitizing in HAC-rendered UI
  - `hac_verify`, `seanaero`, and runtime logging

## Chimera

- Source: `external/chimera`
- Pin: `85aee39f1367439068e71c859f441c105227a32c`
- License: GPL-3.0
- Build: CMake, C++23, Python, MinGW/GCC-style 32-bit build assumptions
- Runtime layout: `strings.dll`, `chimera.ini`, `fonts/`, optional `mods/`
- Loader: replaces/backups Halo `Strings.dll`; can load DLLs from `mods/`
- Upstream explicitly states HAC2/OpenSauce-style DLL mods are unsupported
  because they modify the game in similar ways.
- Feature areas:
  - interpolation/high-FPS fixes
  - many renderer/shader/model/HUD fixes
  - fast loading and fast server listing
  - map downloading and compressed maps
  - custom chat replacement
  - Lua scripting
  - FOV/widescreen/safe-zone controls
  - controller/mouse/QoL commands
  - bookmarks/history/spam-to-join/spectate utilities
  - command/config/localization systems

## OpenSauce

- Source: `external/opensauce`
- Pin: `40c7715a82a3b438d5e04f4f5e5a9edeb59e2618`
- License: GPL-3.0 text in `license/License.txt`
- Notices: `license/Notices.txt` includes zlib, xma_parse permission note,
  GameSpy OpenSDK reference, SevenZipSharp binary references, SGI `slist`,
  TinyXML, Mongoose, and 7zip.
- Build: legacy Visual Studio solutions/projects for Halo1 CE, HEK, installer,
  BlamLib, YeloLib, Xbox/shared areas
- Halo1 CE runtime tree: `OpenSauce/Halo1/Halo1_CE`
- Related Halo1 areas:
  - `Halo1_BlamLib`
  - `Halo1_YeloLib`
  - `Halo1_CheApe`
  - `Halo1_Installer`
  - `Halo1_CE_MapServer`
  - `Halo1_CE_Shaders`
- Feature areas:
  - `.yelo`/OpenSauce modding surface
  - post-processing/shader/tag extensions
  - HEK/tooling support through CheApe/YeloLib
  - installer and file patching tooling
  - Halo1 CE engine extension code

## Index Status

- Source pins: complete for first research pass.
- Buildsystem inventory: complete enough for integration planning.
- Runtime hook/address inventory: generated extracts live under
  `docs/unified/generated/`; ownership review remains manual before ports.
- User-facing feature inventory now includes command and config-key extracts.
- OpenSauce CE inventory now includes project files, CE surfaces, memory-layout
  references, hook references, and notice terms.
