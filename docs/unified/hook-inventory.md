# Unified Hook Inventory

This document tracks runtime patch/hook ownership before features are ported or
merged. It is intentionally conservative: unknown hooks are not approved hooks.

Generated source extracts are written by `scripts/unified/Export-UnifiedInventory.ps1`
under `docs/unified/generated/`. Active runtime ownership is declared in
`docs/unified/hook-owner-manifest.yml` and validated by the unified gates.

Current generated extracts include:

- `hook-operations.csv`: HAC2, Chimera, and OpenSauce hook/write/memory-layout
  references.
- `hook-operation-summary.csv`: grouped hook/write/memory-layout counts by
  source project and operation kind.
- `chimera-signatures.csv`: Chimera `get_signature(...)` uses.
- `hac2-hook-candidates.csv`: HAC2 signature and patch helper candidates.
- `config-keys.csv`: HAC2 preferences and Chimera `chimera.ini` keys.
- `command-overlap.csv`: command names that appear in more than one source
  project.
- `config-overlap.csv`: config key names that appear in more than one source
  project.
- `surface-risk-summary.csv`: known high-level overlap surfaces before runtime
  code is enabled.
- `runtime-surface-files.csv`: files from HAC2, Chimera, and OpenSauce that
  match known runtime surface terms.
- `runtime-surface-summary.csv`: file and match counts per source project and
  runtime surface.
- `merge-readiness.csv`: current decision, initial owner, source-file counts,
  and next action for each suite surface.
- `module-outputs.csv`: build/module output hints.
- `opensauce-ce-surfaces.csv`: top-level Halo1 CE OpenSauce surfaces.

## Ownership Rules

- One active suite owner per runtime surface.
- Direct address/signature matches are treated as conflicts until reviewed.
- Similar feature hooks are treated as potential conflicts even when the byte
  signatures differ.
- A hook can be active only when it has:
  - owner,
  - feature flag,
  - source project and commit,
  - rollback/fallback behavior,
  - offline gate coverage,
  - final in-game test steps.

## Current Owner Summary

| Surface | Current Owner | State | Notes |
| --- | --- | --- | --- |
| Loader | HAC2 | active | `controls/loader.dll` loads local `hac.dll`. |
| Console input | HAC2 | active | HAC2 command hook remains owner. |
| D3D/overlay | HAC2 | active | Optic/bookmark overlay use HAC2 D3D path. |
| Map join/download intercept | HAC2 | active | HAC2 reconnect flow remains owner. |
| Optic audio/render | HAC2 | active | Unique verified HAC2 feature. |
| Chimera hooks | none | indexed only | Runtime ports disabled by default. |
| OpenSauce hooks | none | indexed only | Runtime ports disabled by default. |

`scripts/unified/Test-UnifiedGates.ps1` fails when the manifest declares more
than one active owner for the same `runtime_surface` or when an active surface
is still `undecided`.

## Review Queue

| Candidate | Source | Risk | Required Before Activation |
| --- | --- | --- | --- |
| Fast server listing | Chimera | medium | signature inventory, owner decision, feature flag, offline gate. |
| Map download config/templates | Chimera | medium | compare downloader flow, no reconnect regression, feature flag. |
| High-FPS interpolation | Chimera | high | one fix at a time, render/tick ownership, rollback. |
| Custom chat merge | HAC2 + Chimera | high | renderer ownership, config mapping, visual acceptance pass. |
| FOV/widescreen/HUD merge | HAC2 + Chimera | high | one HUD/FOV owner, duplicate hook audit. |
| `.yelo` support | OpenSauce | high | dependency audit, runtime layout design, render/tag ownership. |

Use `runtime-surface-summary.csv` to choose the next deep-dive area. High match
counts do not prove a conflict by themselves; they identify where manual source
review is required before any port is enabled.
