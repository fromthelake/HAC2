# GPLv3 Unified Client Research Plan

This branch exists to evaluate whether HAC2, Chimera, and OpenSauce ideas can
be combined into a modern open-source Halo Custom Edition 1.0.10 client
enhancement project.

The stable HAC2 baseline remains `public-master` / `v2.0.0-2026-baseline`.

## Ground Rules

- Target Halo Custom Edition Patch 1.0.10.
- Build Win32/x86 only; Halo CE is a 32-bit process.
- Keep this branch GPLv3-compatible.
- Preserve upstream copyright notices and license files.
- Do not import external code until the relevant feature and hook overlap is
  documented.
- Do not break the known-working HAC2 release/package workflow without a
  replacement.

## Phase 1: Inventory

- Record Chimera install layout, loader mechanism, generated DLL name, and
  required runtime files.
- Record OpenSauce install layout, loader mechanism, runtime DLLs, HEK/tooling
  components, and `.yelo` feature surface.
- Compare HAC2, Chimera, and OpenSauce feature areas:
  - Direct3D/render hooks
  - input and console hooks
  - chat replacement/fixes
  - map download and map loading
  - Lua scripting
  - Optic medals and audio
  - high-FPS fixes
  - FOV/interpolation/rendering fixes
  - server browser behavior
  - loader and process startup/shutdown behavior

## Phase 2: Compatibility Matrix

Test separate Halo CE install profiles:

- clean Halo CE 1.0.10
- HAC2 only
- Chimera only
- OpenSauce only
- HAC2 plus Chimera, if attempted
- HAC2 plus OpenSauce, if attempted
- Chimera plus OpenSauce, if attempted

For each profile, record startup, console, multiplayer join, custom map
download, chat, FOV/render behavior, Optic or equivalent feature behavior, and
shutdown behavior.

## Phase 3: Architecture

Choose one runtime owner for each overlapping engine surface. Avoid stacking
multiple independent hooks on the same code path unless the hook order and
failure behavior are explicitly controlled.

Preferred direction:

- keep HAC2 package/release ergonomics where they are already working
- evaluate Chimera high-FPS, renderer, server-list, map, and QoL fixes as
  candidate implementations
- evaluate OpenSauce primarily for `.yelo`/modding-oriented functionality, not
  as default multiplayer behavior
- keep Optic compatibility unless a better script/event/audio path fully
  replaces it

## Phase 4: Selective Integration

Integrate one feature area at a time behind build options or runtime feature
flags. Each integration must build in CI and pass a focused in-game smoke test
before another overlapping area is merged.

Initial candidates:

- Chimera-style high-FPS visual/timing fixes
- server browser improvements
- map download path consolidation
- chat behavior comparison
- Lua/Optic scripting boundary cleanup

## Phase 5: Release Decision

Only produce a public GPLv3 unified-client release after:

- license and notices are complete
- CI builds Win32 Release artifacts
- install/uninstall instructions are updated
- known incompatibilities are documented
- clean Halo CE, HAC2 baseline, and unified-client profiles are tested
