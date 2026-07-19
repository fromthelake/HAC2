# Third-Party Inventory

This file documents the dependencies and vendored legacy code used by the
Visual Studio Code/CMake build.

Branch note: `research/gplv3-unified-client` is a GPLv3 research branch. The
stable HAC2 baseline on `public-master` remains the conservative release path.
This branch may evaluate GPLv3 projects such as Chimera or OpenSauce only after
their license texts, notices, and runtime hook overlap have been inventoried.

`THIRD_PARTY.yml` contains the machine-readable inventory used for release
audits. Full dependency license texts or license notes are stored under
`LICENSES/`.

## Fetched And Verified By CMake

- `Microsoft.DXSDK.D3DX` 9.29.952.8
  - Source: NuGet package `Microsoft.DXSDK.D3DX`.
  - Use: D3DX9 headers, x86 import library, and optional `D3DX9_43.dll` runtime
    used by the Halo CE Direct3D/Optic rendering path.
  - Verification: SHA-256 checked in `src/hac/CMakeLists.txt`.

- Lua 5.1.5
  - Source: `https://www.lua.org/ftp/lua-5.1.5.tar.gz`.
  - Use: Optic pack scripting.
  - Verification: SHA-256 checked in `src/hac/CMakeLists.txt`.

- miniaudio 0.11.25
  - Source: upstream `miniaudio.h` single-header release.
  - Use: Optic custom MP3 playback from pack memory buffers.
  - Verification: SHA-256 checked during CMake download.

## Vendored Legacy Code Still Used

- `src/hac/happyhttp`
  - Use: historical HAC HTTP requests, including map download service calls.
  - Status: still active because map downloading has been verified in-game.
    Future work should replace this with a maintained HTTPS-capable client if
    the remote HAC map service supports it. The preferred replacement is a
    small WinHTTP wrapper to avoid adding another third-party dependency.

- `src/hac/xzip/XUnzip.*`
  - Use: ZIP extraction for map downloads and Optic packs.
  - Status: kept. Unused XZip GUI/test sources were removed. Preferred
    replacement is pinned `miniz` after map and Optic ZIP extraction tests pass.

- `src/hac/xde`
  - Use: x86 instruction decoding for runtime patch/hook support.
  - Status: kept because it is part of the active patching path. Replacement
    requires a hook-installation test pass because failures here can prevent HAC
    from loading.

- `src/hac/jsoncpp.cpp` and `src/hac/json`
  - Use: JSON handling used by existing HAC client code.
  - Status: kept as vendored legacy code.

- `src/hac/rapidxml`
  - Use: XML parsing in the existing client code.
  - Status: kept as vendored legacy code.

## Removed From The Maintained Build Path

- Loader self-updater
  - Removed because runtime HTTP downloads of unsigned DLLs are not appropriate
    for this 2026 fork. Release DLLs should come from GitHub releases or local
    builds.

- libZPlay
  - Removed because Optic audio is now handled by miniaudio.

- `trex` regex and `PasswordMasker`
  - Removed with the old HAC account login/password masking path.

- `happyhttp` and XZip demo/test files
  - Removed because they were not part of the DLL build or runtime feature set.
