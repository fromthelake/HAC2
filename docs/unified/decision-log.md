# Unified Decision Log

Append new decisions at the top of the list.

## 2026-07-19: Source Pins Established

- Decision: use git submodules for HAC2 baseline, Chimera, and OpenSauce.
- Category: source intake.
- Reason: keeps upstream code pinned and reproducible without copying thousands
  of source files into the main tree.
- Alternatives: full vendoring, ad-hoc local clones, download archives.
- Build status: HAC2 suite branch build pending after shell changes.
- Runtime status: no external runtime code enabled.

## 2026-07-19: HAC2 Loader Remains Initial Suite Loader

- Decision: keep HAC2 `controls/loader.dll` plus local `hac.dll` as the suite
  loader for initial phases.
- Category: keep.
- Reason: already verified in Halo CE 1.0.10; Chimera and OpenSauce loaders are
  known overlap/conflict surfaces.
- Alternatives: Chimera `strings.dll`, OpenSauce loader, new loader.
- Build status: supported by current CMake.
- Runtime status: verified before this branch as HAC2 baseline.

## 2026-07-19: External Runtime Hooks Stay Disabled During Inventory

- Decision: Chimera/OpenSauce hook code may be indexed and studied but not
  activated until the conflict matrix names a single owner per surface.
- Category: defer.
- Reason: all projects patch the 32-bit Halo CE process; stacked hooks are the
  main stability risk.
- Alternatives: immediate multi-DLL load, direct source merge.
- Build status: not applicable.
- Runtime status: not active.
