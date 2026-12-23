# Doom 3 Reprisal — Android Port by VER40

Android ARM64 porting work for **Doom 3 Reprisal 1.8.0**, based on the Android Doom 3 runtime **idTech4A++**.

> **Work in progress — not playable yet.** This repository does not currently publish an APK or a working Android game library. Do not treat any intermediate build as a release.

## Fork lineage / project base

This project is a downstream Android porting fork for Reprisal, based on:

- **Android Doom 3 runtime:** [glKarin/com.n0n3m4.diii4a](https://github.com/glKarin/com.n0n3m4.diii4a)
- **Pinned host baseline:** `v1.1.0harmattan73`
- **Android Doom 3 SDK:** [glKarin/idtech4amm_doom3_sdk](https://github.com/glKarin/idtech4amm_doom3_sdk)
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

## Upstream

- Android runtime: https://github.com/glKarin/com.n0n3m4.diii4a
- Android Doom 3 SDK: https://github.com/glKarin/idtech4amm_doom3_sdk
- dhewm3: https://github.com/dhewm/dhewm3

Independent community porting effort; not an official release of Reprisal, id Software or idTech4A++.
