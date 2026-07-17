# HAC2 Third-Party Notice

This fork targets Halo Custom Edition Patch 1.0.10 and is maintained as a
Win32/x86 Visual Studio Code/CMake project.

The maintained release path avoids GPL/LGPL/AGPL dependencies. Dependencies and
vendored legacy components are tracked in `THIRD_PARTY.md` and
`THIRD_PARTY.yml`.

Release packages include:

- HAC2 project license: `LICENSE`
- dependency inventory: `THIRD_PARTY.md`, `THIRD_PARTY.yml`
- dependency license notes: `LICENSES/`
- release file checksums: `checksums.txt`

Some legacy source remains intentionally vendored because it is still part of
verified runtime features. Those components are isolated in the inventory until
they are replaced with license-compatible modern alternatives and manually
tested in Halo CE.
