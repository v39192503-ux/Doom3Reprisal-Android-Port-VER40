# Doom 3 Reprisal — Android Port by VER40

Android ARM64 porting work for **Doom 3 Reprisal 1.8.0**, based on the Android Doom 3 runtime **idTech4A++**.

> **Work in progress — not release-ready.** The ARM64 host engine and Reprisal game module now build, and a locally signed APK candidate has been assembled. It has not been installed or tested in-game, and the wound/blood/burn/dismemberment, UI redraw/copy and playback-time audio paths are integrated. Optional internal-resolution scaling and some common helper exports still use fallbacks. No APK is published here; do not treat the local candidate as a playable release.

## Fork lineage / project base

This project is a downstream Android porting fork for Reprisal, based on:

- **Android Doom 3 runtime:** [glKarin/com.n0n3m4.diii4a](https://github.com/glKarin/com.n0n3m4.diii4a)
- **Pinned host baseline:** `v1.1.0harmattan73` (`ce49510f3b0c04969eab8ebe8238416e84e4f0bb`)
- **Android Doom 3 SDK:** [glKarin/idtech4amm_doom3_sdk](https://github.com/glKarin/idtech4amm_doom3_sdk), branch `android_apk`, commit `7ed8b3780f0aa37dd82b25cf0534136a2006ee1c`
- **Original Reprisal engine/game source:** the Doom 3 Reprisal 1.8.0 Modding Kit, derived from dhewm3 1.5.5.

The port adapts Reprisal's engine and game changes to the Android runtime. It is **not** based on the separate DOOM (2016) Switch recompilation project. The repository is maintained independently so Reprisal-specific patches, compatibility notes and release artifacts remain isolated.

**GitHub fork display note:** the repository is documented as a downstream fork of the idTech4A++ Doom 3 Android project. GitHub's native “forked from” relationship is separate repository metadata; the connected GitHub actions available in this session do not expose GitHub's create-fork endpoint, so this README does not falsely claim that GitHub has attached that native relationship.

## Purpose

- Preserve porting notes, compatibility findings and repeatable build steps.
- Track the exact Android host baseline and Reprisal-specific adaptations.
- Make future Reprisal updates easier to compare, port, build and validate.
- Publish only verified Android-compatible outputs.

## Player-owned files

Original DOOM 3 archives `pak000.pk4` through `pak008.pk4` are required to generate the local Reprisal data package. Keep them in the player's own base directory. Do not upload commercial game archives or generated retail-derived data.

## Documentation

- [Porting status](docs/PORTING_STATUS.md)
- [Build and update workflow](docs/BUILD_AND_UPDATE.md)
- [Asset and redistribution policy](docs/ASSET_POLICY.md)
- [Fork lineage and upstream baseline](docs/FORK_LINEAGE.md)
- [v73 ABI compatibility](docs/ABI_COMPATIBILITY.md)
- [Android data layout](docs/ANDROID_DATA_LAYOUT.md)
- [Release signing continuity](docs/RELEASE_SIGNING.md)

## Current integration notes

- The Reprisal game build tree has been upgraded from the SDK's original v70 engine headers/idlib sources to the pinned v73 host ABI. The compatibility patch is in `patches/reprisal-sdk-v73-abi.patch`.
- Host/app integration is recorded in `patches/idtech4a-v73-reprisal.patch`. Both patches were applied to clean pinned source worktrees successfully.
- `scripts/build-local-termux.sh` successfully repeated the configured local ARM64 build; `scripts/verify-release.sh` passed package identity, signature, ABI and asset-exclusion checks.
- The app defaults to `fs_game=Doom3Reprisal` and sets `fs_devpath` to the DOOM 3 data root. The required folder structure is documented in [Android data layout](docs/ANDROID_DATA_LAYOUT.md).
- The remaining code-level fallbacks are optional internal-resolution scaling and optional common helper exports. Device installation and gameplay checks are outstanding; see [porting status](docs/PORTING_STATUS.md).

## Upstream

- Android runtime: https://github.com/glKarin/com.n0n3m4.diii4a
- Android Doom 3 SDK: https://github.com/glKarin/idtech4amm_doom3_sdk
- dhewm3: https://github.com/dhewm/dhewm3

Independent community porting effort; not an official release of Reprisal, id Software or idTech4A++.
