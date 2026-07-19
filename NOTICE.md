# HAC2 Third-Party Notice

This fork targets Halo Custom Edition Patch 1.0.10 and is maintained as a
Win32/x86 Visual Studio Code/CMake project.

This branch is the GPLv3 unified-client research branch. It is separate from the
stable MIT HAC2 baseline on `public-master`.

Dependencies and vendored legacy components are tracked in `THIRD_PARTY.md` and
`THIRD_PARTY.yml`.

Release packages include:

- HAC2 project license: `LICENSE`
- original HAC2 MIT notice: `LICENSES/HAC2-MIT.txt`
- GPLv3 reference text: `LICENSE-GPLv3.txt`
- unified source pins: `UNIFIED_SOURCES.yml`
- unified research docs: `docs/unified/`
- dependency inventory: `THIRD_PARTY.md`, `THIRD_PARTY.yml`
- dependency license notes: `LICENSES/`
- release file checksums: `checksums.txt`

Some legacy source remains intentionally vendored because it is still part of
verified runtime features. Those components are isolated in the inventory until
they are replaced or superseded by verified alternatives and manually tested in
Halo CE.
