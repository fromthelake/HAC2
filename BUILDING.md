# Building HAC2

This fork is set up for Visual Studio Code with CMake Tools and a 32-bit Visual Studio generator.

## Prerequisites

- Visual Studio 2022 Build Tools with the Desktop development with C++ workload.
- CMake 3.25 or newer.
- Visual Studio Code with the recommended extensions from `.vscode/extensions.json`.
- Halo Custom Edition installed at `C:\Program Files (x86)\Microsoft Games\Halo Custom Edition`.
- D3DX9 headers/libs. By default CMake fetches `Microsoft.DXSDK.D3DX` from NuGet.
- Lua 5.1. By default CMake fetches and builds Lua 5.1.5.
- miniaudio for Optic custom audio playback. By default CMake downloads pinned `miniaudio.h` 0.11.25 into `.deps`.
- Optional: 32-bit Discord RPC headers and import library for Discord Rich Presence.

## Configure

Open the repo folder in VS Code and select the `Visual Studio 2022 Win32` CMake preset.

From a terminal:

```powershell
cmake --preset vs2022-win32
```

To use local dependencies instead of fetched ones:

```powershell
cmake --preset vs2022-win32 `
  -DHAC_FETCH_D3DX=OFF `
  -DHAC_DIRECTX_SDK_DIR="C:/Program Files (x86)/Microsoft DirectX SDK (June 2010)" `
  -DHAC_BUNDLED_LUA=OFF `
  -DHAC_LUA_DIR="C:/path/to/lua-x86"
```

To disable default Optic custom audio playback:

```powershell
cmake --preset vs2022-win32 `
  -DHAC_ENABLE_OPTIC_AUDIO=OFF
```

To omit manual fork/test commands such as `seanaero` from a public-style build:

```powershell
cmake --preset vs2022-win32 `
  -DHAC_ENABLE_TEST_COMMANDS=OFF
```

To build optional legacy integrations:

```powershell
cmake --preset vs2022-win32 `
  -DHAC_ENABLE_DISCORD=ON `
  -DHAC_DISCORD_RPC_DIR="C:/path/to/discord-rpc-x86"
```

The default miniaudio path is the maintained 2026 Optic audio build path.

## Build

```powershell
cmake --build --preset debug
cmake --build --preset relwithdebinfo
cmake --build --preset release
```

Build output is written under `out/build/vs2022-win32/bin/<configuration>`.

## Stage A Release Folder

To create a copy-ready Release folder for manual install or GitHub release
upload:

```powershell
cmake --build --preset stage-release -- /m
```

The staged output is written to:

```text
out/build/vs2022-win32/package/HAC2-2.0.0-Release
```

It contains `hac.dll`, `controls\loader.dll`, documentation, and `D3DX9_43.dll`
when CMake found the fetched DirectX runtime DLL. The same target also writes a
release ZIP and ZIP checksum next to the staged folder:

```text
out/build/vs2022-win32/package/HAC2-2.0.0-Release.zip
out/build/vs2022-win32/package/HAC2-2.0.0-Release.zip.sha256
```

The staged folder contains `checksums.txt` with SHA-256 hashes for all packaged
files.

The staged folder also contains `scripts/Install-HAC2.ps1`, which installs the
staged files with backups and post-copy SHA-256 verification. It requests
administrator rights automatically when installing into `Program Files (x86)`.

## Deploy To Halo CE

The deploy target copies:

- `hac.dll` to the Halo CE install root.
- `loader.dll` to `controls\loader.dll`.
- `D3DX9_43.dll` to the Halo CE install root when CMake fetched the D3DX NuGet package.

Run VS Code as administrator, or use an elevated terminal, because `Program Files (x86)` is protected:

```powershell
cmake --build --preset deploy-debug
```

For normal local testing, `RelWithDebInfo` is usually the best deploy target because it is optimized but still has debug symbols:

```powershell
cmake --build --preset deploy-relwithdebinfo
```

Override the Halo install location if needed:

```powershell
cmake --preset vs2022-win32 -DHAC_GAME_DIR="D:/Games/Halo Custom Edition"
```

## Manual Install

If you do not use the deploy target, copy the files manually from:

```text
out/build/vs2022-win32/bin/<configuration>
```

to the Halo CE install:

```text
hac.dll    -> C:\Program Files (x86)\Microsoft Games\Halo Custom Edition\hac.dll
loader.dll -> C:\Program Files (x86)\Microsoft Games\Halo Custom Edition\controls\loader.dll
```

If your system does not already have the legacy D3DX9 runtime installed, also copy the x86 `D3DX9_43.dll` found by CMake to:

```text
C:\Program Files (x86)\Microsoft Games\Halo Custom Edition\D3DX9_43.dll
```

Do not replace `controls\Controls.dll`.

## Running Halo CE

No special shortcut arguments are required for HAC2 to load.

Halo CE loads DLLs from its `controls` directory. The installed `controls\loader.dll` is loaded by the game and then loads `hac.dll` from the Halo CE install root. That means the normal Halo CE shortcut can be used:

```text
C:\Program Files (x86)\Microsoft Games\Halo Custom Edition\haloce.exe
```

Shortcut arguments are only needed for normal Halo preferences, not for HAC2 itself. For verification, create or edit a shortcut with `-console` so you can type a HAC test command:

```text
"C:\Program Files (x86)\Microsoft Games\Halo Custom Edition\haloce.exe" -console
```

Do not use `-devmode` for this basic load test.

After launch, open the Halo console and run:

```text
seanaero
```

If HAC2 is loaded and the console hook is active, it should print:

```text
v011 "Wake me, when you need me."
```

The command should also play `audio/untouchable.mp3` from the installed Optic
packs when the default miniaudio backend is active.

For the official build/runtime check, run:

```text
hac_verify
hac_verify audio
```
