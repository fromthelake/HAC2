# Unified Feature Matrix

Decision categories: `keep`, `replace`, `merge`, `compose`, `adapter`,
`defer`, `drop`.

| Feature Area | HAC2 | Chimera | OpenSauce | Initial Decision | Rationale |
| --- | --- | --- | --- | --- | --- |
| Loader/install | `controls/loader.dll` loads local `hac.dll` | `strings.dll` replacement plus optional `mods/` loader | own legacy installer/runtime layout | keep HAC2 | HAC2 loader is already tested with Halo CE 1.0.10 and does not replace stock `Strings.dll`. |
| Release/package | CMake stage ZIP, checksums, installer script | no matching VS Code/MSVC release flow | legacy installer projects | keep HAC2 | Current package flow is reproducible and known working. |
| Runtime status | `hac_verify`, `seanaero` | `chimera`/about/signature commands | project/tooling specific | merge | Add suite-level status while preserving HAC2 commands. |
| Optic medals/audio | complete Optic pack support with miniaudio | no Optic equivalent | no Optic equivalent | keep HAC2 | Verified in-game and unique to HAC2. |
| Map downloader | working map download/reconnect path | map download plus configurable template/compressed map context | map-server/tooling areas | merge candidate | HAC2 flow is verified; Chimera may improve source/config/compressed handling. |
| Server browser | HAC UI sanitizing, server join helpers | fast server listing, master server commands | network/tooling code | merge candidate | Likely complementary if implemented through one server-list owner. |
| Chat | custom chat renderer and settings | replacement chat plus block IP/server-message options | tag/interface systems | merge candidate | Needs visual/runtime comparison; one renderer owner only. |
| FOV/widescreen/HUD | HAC FOV, widescreen HUD, HUD scaling | FOV, widescreen fix, safe zones, HUD font fixes | HUD/tag extensions | merge candidate | Strong overlap; choose one hook owner and compose config. |
| High-FPS/interpolation | limited fixes; console fade hook removed | broad interpolation/timing/fade fixes | possible render/tag side effects | replace/merge candidate | Chimera has the stronger feature surface; must port one fix at a time. |
| Renderer/shader fixes | Optic D3D overlay, scope blur/camo/limits | broad shader/render/model fixes | post-processing/shader extension stack | compose candidate | D3D hook owner must be unified before combining overlays/fixes. |
| Bookmarks/history/queue | bookmarks, queue, Alt+number join | bookmarks/history/spam-to-join | none identified | merge candidate | User-facing workflows overlap but may complement each other. |
| Sightjacker/timers | present and tested | spectate/player commands | none identified | keep HAC2 | HAC2 feature is known and server-aware. |
| Lua scripting | Optic Lua 5.1.5 | Chimera Lua scripting | possible scripting/tooling context | compose candidate | Keep APIs separate initially; evaluate shared event bridge later. |
| `.yelo`/modding | none | not primary focus | primary OpenSauce strength | defer OpenSauce | Needs dependency and runtime impact audit before porting. |
| HEK/tooling | none | compressor/tool context | CheApe/YeloLib/tooling | defer OpenSauce | Useful but outside first runtime client build. |
| Auto-update | removed | removed update check | legacy installer/update context | drop | Runtime self-updaters are not allowed. |

## Generated Scan Coverage

- HAC2 commands: `docs/unified/generated/hac2-commands.csv`
- Chimera commands: `docs/unified/generated/chimera-commands.csv`
- HAC2/Chimera config keys: `docs/unified/generated/config-keys.csv`
- Hook/write/memory-layout references: `docs/unified/generated/hook-operations.csv`
- Hook/write/memory-layout summary: `docs/unified/generated/hook-operation-summary.csv`
- Command overlap report: `docs/unified/generated/command-overlap.csv`
- Config overlap report: `docs/unified/generated/config-overlap.csv`
- Runtime surface risk summary: `docs/unified/generated/surface-risk-summary.csv`
- Runtime surface file index: `docs/unified/generated/runtime-surface-files.csv`
- Runtime surface count summary: `docs/unified/generated/runtime-surface-summary.csv`
- Merge readiness report: `docs/unified/generated/merge-readiness.csv`
- OpenSauce CE surfaces: `docs/unified/generated/opensauce-ce-surfaces.csv`
- Notice terms: `docs/unified/generated/third-party-notices.csv`

The authoritative active-owner list is `docs/unified/hook-owner-manifest.yml`.
Feature rows may name candidates, but runtime activation requires the manifest
to contain exactly one active owner for the affected runtime surface.
