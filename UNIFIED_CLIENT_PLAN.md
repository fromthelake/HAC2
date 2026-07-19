# Halo CE 2026 Unified Suite Plan

This branch is the GPLv3 research branch for building a unified Halo Custom
Edition 1.0.10 client enhancement suite from HAC2, Chimera, and OpenSauce.

The stable HAC2 baseline remains `public-master` / `v2.0.0-2026-baseline`.

## Goals

- Keep the project open-source under GPLv3 for this branch.
- Preserve the known-working HAC2 2026 build and release workflow as the
  fallback baseline.
- Bring HAC2, Chimera, and OpenSauce functionality together without runtime
  hook conflicts.
- Choose, replace, compose, or merge features based on evidence rather than
  project origin.
- Maintain documentation during development so the final README can explain
  what was included, what was dropped, and why.
- Work autonomously as far as possible. In-game testing is reserved for
  production-candidate validation unless an issue cannot be understood without
  running Halo CE.

## Source Intake

Pinned sources are tracked through git submodules and documented in
`UNIFIED_SOURCES.yml`.

- `external/hac2-baseline`
- `external/chimera`
- `external/opensauce`

The release ZIP does not include the full external source trees. Developers use
Git submodules to fetch them when working on integration.

## Inventory And Decisions

Living documents are kept under `docs/unified/`:

- `project-index.md`: what each project does.
- `feature-matrix.md`: how project features overlap.
- `conflict-and-merge-matrix.md`: keep/replace/merge/compose/adapter/defer/drop
  decisions.
- `decision-log.md`: append-only decision history.
- `hook-inventory.md`: hook/signature ownership and collision notes.
- `test-plan.md`: build, package, runtime, compatibility, and merge tests.

Every runtime feature port must have:

- source project and commit,
- feature owner,
- hook/address/signature overlap notes,
- build flag,
- feature-off fallback behavior,
- documented runtime test steps.

## Architecture

The first runtime owner is HAC2:

- `controls/loader.dll` loads local `hac.dll`.
- No Chimera `strings.dll` loader is installed by the suite.
- No OpenSauce loader is installed by the suite.
- `suite_status` reports branch/source pins/feature flags and detects external
  install traces without modifying files.

Future architecture should add one shared suite layer:

- module lifecycle: `discover`, `configure`, `install_hooks`, `on_map_load`,
  `on_frame`, `shutdown`,
- hook registry,
- event bus,
- config registry,
- render/audio facade,
- status/logging facade.

If two projects patch the same runtime surface, hooks must not be stacked
blindly. A single suite hook owns the surface and calls composed behaviors in a
controlled order.

Autonomous work must establish safety infrastructure before feature ports:

- generated source inventories,
- source/license validation gates,
- hook-owner collision checks,
- package content checks,
- installer dry-run checks,
- offline tests for parsers and validators.

## Initial Feature Ownership

- Loader/package/release: keep HAC2.
- Optic medals/audio: keep HAC2.
- Map downloader: keep HAC2 initially; evaluate Chimera for configurable
  templates/compressed map support.
- Server browser: merge candidate; Chimera fast listing plus HAC2 sanitizing.
- High-FPS/interpolation: Chimera is primary candidate.
- Render/shader fixes: compose candidate through one future D3D/render service.
- Chat: merge candidate after visual/runtime comparison.
- FOV/widescreen/HUD: merge candidate with one suite owner.
- Bookmarks/queue/history: HAC2 initially; Chimera history/spam-to-join may
  complement it.
- Sightjacker/timers: keep HAC2 unless a better replacement is proven.
- OpenSauce `.yelo`/modding: defer until dependency/notices/runtime impact are
  audited.
- OpenSauce HEK/tooling: defer as a separate tool deliverable from the client
  DLL.
- Runtime auto-update: drop.

## Build Phases

1. Source intake
   - Pin submodules.
   - Record licenses, notices, buildsystems, outputs, install layouts.
   - Do not activate external runtime code.
2. Full feature indexing
   - Index commands, fixes, hooks, config keys, DLLs, user-facing features.
   - Expand feature and conflict matrices.
3. Merge design
   - Choose `keep`, `replace`, `merge`, `compose`, `adapter`, `defer`, or
     `drop` for each feature area.
   - Design shared suite services needed by selected merges.
4. Suite shell
   - Add source pins, docs, CMake flags, package metadata, conflict detection,
     and `suite_status`.
   - HAC2 baseline behavior must remain unchanged.
5. Autonomous gates
   - Add scripts for source inventory generation and suite validation.
   - Make validation fail on unpinned submodules, missing notices, package
     omissions, failed builds, installer dry-run failure, or duplicate active
     hook owners.
   - Continue without in-game tests while gates pass.
6. Low-risk merges
   - Status/config/logging/docs/server-text sanitation/package changes.
   - Server browser or map-download improvements only after conflict owners are
     confirmed.
7. Runtime hook merges
   - High-FPS/render/FOV/chat one domain at a time.
   - Feature flags required.
   - Feature-off returns to baseline.
8. OpenSauce integration
   - Start with `.yelo`/modding inventory and detection.
   - Port only CE-relevant pieces without unresolved binary/proprietary
     dependency issues.
9. Production candidate and suite release
   - New suite name/versioning.
   - GitHub release ZIP with installer, uninstall guide, checksums, notices,
     source inventory, known issues, and final README.
   - Full in-game test pass happens here.

## Test Requirements

- Configure/build Release, Debug, RelWithDebInfo as Win32.
- Stage release ZIP and verify included license/source/decision docs.
- Run source pin/license/notice validation.
- Run hook-owner collision validation.
- Run installer dry-run to a temporary directory.
- Detect Chimera/OpenSauce traces without modifying files through the
  `suite_status` implementation.
- For every future port: test feature off, feature on, conflict detection, and
  clean shutdown in the final in-game pass.
- Do not require user in-game testing between every merge. Escalate to manual
  in-game testing only for blockers that cannot be diagnosed offline.
