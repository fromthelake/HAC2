# Changelog

This changelog tracks changes made from the recovered/original HAC2 fork state
while modernizing the project for Visual Studio Code, CMake, and Halo Custom
Edition Patch 1.0.10.

## Unreleased - Visual Studio Code / 2026 Modernization

### Added

- Added git submodule source pins for the GPLv3 unified-client research branch:
  HAC2 baseline, Chimera, and OpenSauce.
- Added `UNIFIED_SOURCES.yml` plus `docs/unified/` project index, feature
  matrix, conflict/merge matrix, decision log, and suite test plan.
- Added `suite_status`, a read-only in-game command that reports suite branch,
  pinned source commits, feature flags, and detected Chimera/OpenSauce install
  traces.
- Added CMake feature flags for the suite shell and future Chimera/OpenSauce
  runtime ports. External runtime ports remain disabled by default.
- Added unified inventory and validation scripts for autonomous source pin,
  license, package, generated inventory, and installer dry-run checks.
- Added a `suite-inventory` CMake target and `hook-inventory.md`.
- Expanded generated suite inventories with config keys, hook/write operations,
  module outputs, OpenSauce CE surfaces, source tree entries, and notice terms.
- Added `docs/unified/hook-owner-manifest.yml` plus generated command/config
  overlap, hook-operation summary, and runtime surface risk reports. Unified
  gates now fail on duplicate active runtime owners.
- Added generated runtime-surface file and summary indexes to guide future
  HAC2/Chimera/OpenSauce merge decisions before runtime ports are enabled.
- Added generated merge-readiness reporting with per-surface owner, decision,
  source count, risk, and next-action data.
- Added `release-manifest.json` generation to staged release ZIPs for GitHub
  Release verification.
- Added a generated `.zip.release.md` sidecar for GitHub Release descriptions.
- Added a root CMake build targeting Win32/x86 with Visual Studio 2022
  Build Tools-era MSVC.
- Added `CMakePresets.json` for Debug, Release, RelWithDebInfo, and deploy
  workflows.
- Added VS Code workspace files for CMake Tools, build tasks, launch metadata,
  and recommended extensions.
- Added `BUILDING.md` with configure, build, deploy, manual install, and
  `-console` verification steps.
- Added concise runtime verification instructions to `README.md` and
  `BUILDING.md` for release users and maintainers.
- Added `CHANGELOG.md` to keep a running audit trail of changes from the
  original fork.
- Added the `seanaero` console command as a small in-game load verification
  command. The current build marker is `v011 "Wake me, when you need me."`.
- Added an Optic audio smoke test to `seanaero`; it plays
  `audio/untouchable.mp3` from the installed `halo3`, `halo4`, or `haloreach`
  Optic packs when available.
- Added CMake fetching for the Microsoft `Microsoft.DXSDK.D3DX` NuGet package
  so the project can build without a machine-wide DirectX SDK June 2010
  install.
- Added CMake fetching/building for Lua 5.1.5 so Optic scripting does not
  require a manually prepared Lua SDK.
- Added default Optic custom audio playback through pinned `miniaudio.h`
  0.11.25 with SHA-256 verification.
- Added SHA-256 verification for the fetched `Microsoft.DXSDK.D3DX` NuGet
  package and Lua 5.1.5 source archive.
- Added a `stage-release` build target/preset that creates a copy-ready Release
  folder for GitHub release uploads or manual installation.
- Added `THIRD_PARTY.md` to document maintained dependencies and vendored
  legacy code that still remains in the active build path.
- Added `THIRD_PARTY.yml`, `NOTICE.md`, and `LICENSES/` for release-oriented
  dependency/license inventory.
- Added GitHub Actions coverage for Win32 configure/build/package.
- Added release ZIP creation, per-file `checksums.txt`, and ZIP SHA-256 output
  to the `stage-release` target.
- Added `scripts/Install-HAC2.ps1` to install staged releases with process
  checks, backups, and post-copy SHA-256 verification.
- Added `hac_verify` as the official build/runtime verification command.
- Added optional runtime file logging through `HAC_ENABLE_FILE_LOGGING` and
  `HAC_LOG_FILE`.
- Added conservative `.clang-format` and `.clang-tidy` configuration for new
  modernization work.
- Added display-text sanitizing for HAC-rendered server/query text so leading
  invisible/control characters do not leak into bookmark and server helper UI.
- Added `HAC_ENABLE_TEST_COMMANDS` so manual verification commands can be
  excluded from future public release builds without source edits.

### Changed

- Moved the maintained target to a documented Halo Custom Edition Patch 1.0.10
  Win32/x86 build, installed by default under
  `C:\Program Files (x86)\Microsoft Games\Halo Custom Edition`.
- Replaced Visual Studio 2010-era project assumptions with a CMake/VS Code
  workflow.
- Replaced small Boost usages with standard C++ and local helpers so Boost is
  no longer required for the default build.
- Switched resource includes from `afxres.h` to `winres.h` so the project does
  not require MFC headers.
- Updated Lua include handling so bundled Lua C headers can be consumed cleanly
  from C++.
- Changed Optic pack binary storage to use array-aware smart pointers for
  ZIP-extracted image/audio buffers.
- Changed Optic audio from the old libZPlay default path to miniaudio. The
  external pack format and Lua `queue_audio(...)` API remain unchanged.
- Made optional Discord RPC support disabled by default.
- Changed the loader to local-only loading. It now loads `hac.dll` from the Halo
  CE install root and no longer downloads runtime DLLs from historical HTTP
  infrastructure.
- Refactored bookmark display and mutation around a snapshot/lock pattern to
  avoid the old fragile display loop and shared-vector races.
- Changed bookmark list output to use a small D3D overlay instead of relying on
  Halo's console fade timing.
- Tuned the bookmark overlay toward Halo CE's restrained HUD style with smaller
  text and a less intrusive screen position.
- Hardened console command argument handling so missing arguments print usage
  messages instead of indexing past the parsed argument list.
- Added a terminal input filter for the console-toggle key so opening the Halo
  console with the grave/backtick key does not leave that character as the first
  typed command character.
- Changed the Halo quit callback to stop HAC subscriber threads during the game
  quit path.

### Fixed

- Fixed the console command post-processing/history writes so HAC commands and
  unknown commands do not destabilize Halo CE after output.
- Fixed the terminal history locator condition in `InitHooks.cpp`.
- Disabled the legacy console fade-speed hook after runtime testing showed it
  caused crashes at 120 Hz when closing the console after command output.
- Disabled the legacy terminal password-mask hook because the old HAC account
  login path is not active in this build.
- Fixed a `NetEvents.cpp` assignment bug where server info type handling used a
  comparison instead of assignment.
- Fixed `ParticleLimits.cpp` ownership and 32-bit patching assumptions.
- Added missing includes and MSVC warning handling needed for the modern build.
- Documented the MSXML 4 dependency for Halo CE's stock `.ksml` chat UI and the
  bundled `redist\msxmlenu.msi` fix.
- Fixed bookmark display pulsing/stacking introduced by repeated redraw attempts
  at high refresh rates.
- Fixed F5 bookmark visibility at high refresh rates without re-enabling the
  legacy console fade hook.
- Fixed saved bookmark names preserving invisible leading characters from server
  names used to game server-list ordering.
- Fixed a map-download request encoding overflow where long map names could
  write past a fixed 64-byte stack buffer.
- Hardened map downloads against invalid map names, path traversal, malformed
  mirror metadata, oversized mirror responses, missing `Content-Length`, and
  local write failures.

### Removed Or Left Out By Default

- Anticheat is not built. The recovered sources reference missing
  `Anticheat.cpp/.h` and `Antidebug.cpp/.h` files, and the released client path
  already supported No-AC builds.
- `hacencrypt.exe` is not used. The old post-build encryption step references a
  binary/project that is not present and is not needed for local Halo CE 1.0.10
  testing.
- Private font support is disabled by default because the referenced
  `encfont.h` asset is not present.
- Legacy HAC account login is not advertised as supported because command-side
  MD5/login dispatch and the historical account service connection path are
  incomplete/disabled in the recovered code.
- Removed the legacy loader self-update path that downloaded `hac.dll` over old
  HTTP behavior into `%TEMP%`.
- Removed libZPlay from the maintained build path now that miniaudio handles
  Optic custom MP3 playback.
- Removed the legacy HAC account password-masker hook and its bundled `trex`
  regex dependency.
- Removed unused bundled demo/test files from `happyhttp` and the unused XZip
  GUI/test sources while keeping active `happyhttp`, XDE, JsonCpp, and XUnzip
  code required by current HAC2 features.
- The old bundled `librsync-0.9.7` tree is not part of the modern CMake build
  because the current HAC client path does not use it.

### Verified

- Debug, Release, and RelWithDebInfo builds complete with the Visual Studio
  2022 Win32 preset.
- `hac.dll` and `loader.dll` are produced under
  `out/build/vs2022-win32/bin/<configuration>`.
- Halo CE starts with the deployed DLLs.
- Console open/close is stable after command output.
- `seanaero`, `about`, safe console commands, FOV adjustment, HUD color
  adjustment, custom chat, sightjacker, Alt-number bookmark join, and map
  downloading have been manually tested.
- Optic pack loading, Lua/image-based medal events, and custom MP3 playback
  through miniaudio have been manually tested in-game.
- Stock and HAC custom chat render after installing the 32-bit MSXML 4 runtime
  from the Halo CE redist folder.

### Known Remaining Work

- Some bookmark hotkeys may still be frame-rate sensitive at 120 Hz and should
  be monitored during manual runtime testing.
- Stock Halo CE server-browser ordering is still engine-owned. HAC cleans
  server/query names in its own UI, but changing the browser sort key needs a
  separate runtime hook against the server-list data.
- Timer command execution has been smoke-tested, but the full in-game timer
  behavior still needs validation on a known supported map/scenario.
- `haloce.exe -console -window` can remain as a background process after exit.
  This was reproduced with HAC2 disabled, so it is documented as base Halo
  CE/windowed-mode behavior. Use `-console` without `-window` for routine HAC2
  validation.
