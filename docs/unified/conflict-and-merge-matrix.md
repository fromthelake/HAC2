# Conflict And Merge Matrix

This matrix decides how overlapping functionality may enter the suite.

## Decision Rules

- `keep`: one existing implementation remains the suite implementation.
- `replace`: one implementation fully supersedes another.
- `merge`: multiple implementations become one suite feature.
- `compose`: separate features share suite services without becoming one feature.
- `adapter`: existing implementation remains but is exposed through a suite API.
- `defer`: useful but too risky or unclear for the current phase.
- `drop`: intentionally excluded.

## Current Decisions

| Surface | Risk | Decision | Owner | Contributors | Notes |
| --- | --- | --- | --- | --- | --- |
| Process loader | high | keep | HAC2 | none yet | Do not install Chimera `strings.dll` or OpenSauce loader in parallel. |
| DLL mod loading | high | defer | none | Chimera | Chimera `mods/` loader is not enabled in the suite runtime. |
| D3D/end-scene rendering | high | compose | HAC2 initially | Chimera/OpenSauce later | One future render service must own hook order. |
| Console input | high | keep | HAC2 | Chimera command ideas later | HAC2 console path is crash-tested after fixes. |
| Custom chat | high | merge candidate | undecided | HAC2, Chimera | Requires side-by-side runtime visual test before choosing renderer owner. |
| FOV/widescreen/HUD | high | merge candidate | undecided | HAC2, Chimera, OpenSauce tag knowledge | Must avoid duplicate writes to FOV/HUD code paths. |
| High-FPS/interpolation | high | replace/merge candidate | Chimera candidate | HAC2 test harness | Port smallest high-FPS fix first. |
| Server browser/listing | medium | merge candidate | Chimera candidate | HAC2 sanitizing | Combine speed/sort fixes with text sanitizing if addresses do not collide. |
| Map download | medium | merge candidate | HAC2 initially | Chimera | HAC2 reconnect flow stays until Chimera path is proven. |
| Optic medals/audio | low | keep | HAC2 | possible Chimera event adapter later | Optic is unique and verified. |
| Bookmarks/queue/history | medium | merge candidate | HAC2 initially | Chimera | Merge only after data-format compatibility decision. |
| `.yelo` modding | high | defer | OpenSauce candidate | none yet | Requires full OpenSauce dependency and runtime audit. |
| HEK/tooling | medium | defer | OpenSauce candidate | none yet | Separate tool deliverable from client DLL. |
| Runtime auto-update | high | drop | none | none | No unsigned runtime self-updaters. |

## Merge Gate

A merge may proceed only when:

- feature matrix row has a chosen decision,
- hook/address/signature overlap is documented,
- one suite owner is named,
- `docs/unified/hook-owner-manifest.yml` contains no active owner collision for
  the runtime surface,
- feature has a build flag,
- feature-off returns to baseline behavior,
- in-game smoke test steps are documented before runtime testing begins.
