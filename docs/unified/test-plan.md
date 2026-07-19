# Unified Suite Test Plan

This test plan is maintained with the suite branch and replaces ad-hoc personal
test notes.

## Build Verification

- Configure: `cmake --preset vs2022-win32`
- Build Release: `cmake --build --preset release -- /m`
- Build Debug: `cmake --build --preset debug -- /m`
- Build RelWithDebInfo: `cmake --build --preset relwithdebinfo -- /m`
- Stage package: `cmake --build --preset stage-release -- /m`
- Generate inventory: `cmake --build --preset release --target suite-inventory`
- Suite gates: `powershell -ExecutionPolicy Bypass -File scripts/unified/Test-UnifiedGates.ps1`

The suite gates regenerate inventory and validate source pins, licenses,
required documentation, generated overlap reports, package contents, installer
dry-run behavior, runtime-surface scan output, merge-readiness output, and the
hook-owner manifest.

Expected package contents include:

- `hac.dll`
- `controls/loader.dll`
- `LICENSE`
- `LICENSE-GPLv3.txt`
- `LICENSES/HAC2-MIT.txt`
- `UNIFIED_CLIENT_PLAN.md`
- `UNIFIED_SOURCES.yml`
- `docs/unified/`

## Runtime Baseline

Runtime baseline testing is deferred until the suite is a production candidate,
unless a blocker cannot be diagnosed through build/static/package gates.

Use Halo Custom Edition 1.0.10 with the suite package installed in the same
layout as HAC2 baseline.

- Start Halo CE with `-console`.
- Run `hac_verify`.
- Run `suite_status`.
- Run `seanaero`.
- Open and close the console after command output.
- Join a normal server.
- Join a server running a missing custom map and verify download/reconnect.
- Load an Optic pack and verify visuals/audio.
- Verify custom chat visibility.
- Verify bookmarks/F5 and Alt+number join.
- Exit the game and check for unexpected stuck process outside the known
  `-window` behavior.

## Compatibility Detection

The suite must warn only; it must not delete or rename user files.

- Chimera traces: `strings.dll`, `chimera.ini`, `fonts/`, `mods/`.
- OpenSauce traces: `OpenSauce`, `OS_*.dll`, `.yelo`, `YeloSettings.xml`.

## Feature Merge Tests

For every future merged feature:

- Feature flag off: HAC2 baseline behavior remains.
- Feature flag on: merged behavior works.
- Conflicting install traces: warning only.
- One owner initializes the hook/surface.
- Runtime result is recorded in `docs/unified/decision-log.md`.

Before final in-game testing, every feature merge must pass:

- source inventory generation,
- license/notice validation,
- hook-owner collision validation,
- package content validation,
- installer dry-run validation.
