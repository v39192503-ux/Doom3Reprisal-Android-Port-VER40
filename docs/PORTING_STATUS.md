# Porting status — Doom 3 Reprisal 1.8.0

Updated: 2026-12-22

## Target and source lineage
- Mod: Doom 3 Reprisal 1.8.0 Modding Kit.
- Android host project: glKarin/com.n0n3m4.diii4a.
- Exact pinned Android host tag: v1.1.0harmattan73.
- Host tag commit: ce49510f3b0c04969eab8ebe8238416e84e4f0bb.
- Android Doom 3 SDK: glKarin/idtech4amm_doom3_sdk.
- Target ABI: Android ARM64 (arm64-v8a).
- Original engine base: modified dhewm3 1.5.5.
- dhewm3 comparison base: 455b88e8dff2be822f08eb498f51b383e851fa38.

## Confirmed inputs and local data
- User supplied DOOM 3 base directory contains pak000.pk4 through pak008.pk4.
- Modding Kit includes Doom3Reprisal/source/ and build scripts.
- Windows x64 package includes Doom3Reprisal/reprisal.pk4 (about 94 MiB).
- build_assets.py ran against the user's base directory in an isolated copy.
- Generated reprisal.pk4: 97,769,430 bytes, 668 ZIP entries; integrity test passed.
- Generated reprisal_local.pk4: 29,508,205 bytes, 301 ZIP entries; integrity test passed.
- Both packages are retained locally under the private work tree and Android Download work folder. They are intentionally not uploaded because the local package derives from retail DOOM 3 data.

## Fork / repository relationship
- This repository is the independently maintained downstream Reprisal Android porting fork based on glKarin/com.n0n3m4.diii4a, pinned to v1.1.0harmattan73.
- It is not based on v39192503-ux/doom-port-V2.1.0; that repository is the separate DOOM (2016) project.
- The GitHub integration exposed in this session does not provide the native create-fork endpoint. The upstream/downstream lineage is documented in README.md and docs/FORK_LINEAGE.md; GitHub's native “forked from” banner has not been set.

## Source compatibility analysis
1. Reprisal is not data-only. It uses HARDLINK_GAME=ON and builds a custom dhewm3 executable while changing engine and game systems.
2. Compared with upstream dhewm3 1.5.5, the kit has 156 modified files and 53 new files.
3. Engine changes include renderer/wound types and functions, gore/dismemberment rendering, filesystem/load-order behavior, physics/gameplay and HUD/UI changes.
4. Three-way comparison against v73 found 147 conflicted files and 471 conflict hunks; only 4 changed files merged cleanly and 5 changed files were absent from the target. Blind overlay is unsafe.

## ARM64 build and v73 alignment
- Termux native ARM64 Clang compiled the idlib static library successfully during the v73-aligned build attempt.
- The Reprisal CMake identifier was corrected in the isolated working copy from patch 70 to patch 73; a backup remains at `neo-reprisal/CMakeLists.txt.pre-v73.bak`.
- CMake configures and generates successfully and reports `1.1.0harmattan73`; the generated compiler command also carries `_IDTECH4AMM_PATCH=73`.
- Initial game compilation exposed missing Reprisal renderer declarations (`modelBlood_t`, `woundHeatKind_t`, `modelWoundType_t`, permanent decal lifetime and related wound/burn state). The first compatibility pass imported the corresponding declarations and entity fields into the isolated game-facing renderer header.
- After those declarations were restored, the earlier invalid conversions involving `idMultiModelAF`, `idChain` and `idAFAttachment` disappeared from the compiler diagnostics. They were cascading errors caused by the invalid base `idEntity` definition, not evidence that the class inheritance itself needed casts.
- Further game compilation progressed through additional source files after correcting a case-sensitive `FX.h` include, adding the missing Reprisal `CampaignSkill.h`, restoring Reprisal user-command flag definitions, and adding the playback-position method declaration to the game/host sound interfaces.
- The current game build still fails on API gaps: `idGameEditExt` is used by implementation files but is not declared in the Reprisal game headers; the game source also calls `idCommon` extension hooks (`SetCallback`, `GetAdditionalFunction`, and associated callback/function identifiers) that are absent from the pinned Android host interface. These require deliberate compatibility work, not blind stubs.
- The next build log also exposed a missing Reprisal weapon-depth enum; that declaration was restored in the isolated game-facing renderer header.
- A renderer directory comparison between the Modding Kit and Android host found 72 differing common renderer files, 7 renderer files present only in the kit, and Android-host-only renderer files. The renderer cannot be safely replaced wholesale; the wound/decal/burn functionality must be ported selectively into the v73 renderer and built into the host.
- The game-facing renderer declarations added so far are only compile-stage compatibility work. The Android host renderer does not yet implement the complete Reprisal wound, decal, model-trace, torso-anchor and corpse-burn behavior. The sound playback-position declaration also still needs its host-side implementation and runtime verification.
- The separate Android SDK checkout remains branch `android_apk`, commit `7ed8b3780f0aa37dd82b25cf0534136a2006ee1c`, with its own patch-70 CMake identity. It is not proven to be a matching v73 SDK.
- No usable `libgame.so`, final APK or installable Android package has been produced.
- The host app is not installed in the current Termux environment, so runtime validation has not yet been possible.

## Current deliverables
- Local data package generation: completed and ZIP-validated.
- Public repository: https://github.com/v39192503-ux/Doom3Reprisal-Android-Port-VER40
- README and docs record the selected upstream baseline, fork lineage, local asset policy and compatibility blockers.
- Original Modding Kit and Windows release folders are preserved.
- All working source/build clones remain isolated under `~/Doom3Reprisal-Android-Work/`.

## Release gate — do not distribute before all pass
1. Port Reprisal renderer/game/engine changes selectively to exact v73.
2. Build the ARM64 native component using the exact v73 source baseline and toolchain.
3. Link/load the component in the Android host using its documented mod library mechanism.
4. Package the mod data in the correct host filesystem layout without retail game archives.
5. Install on a real Android device and verify startup, campaign/map loading, renderer/gore, saves, input, audio and stability.
6. Produce SHA-256 checksums and publish the APK only after the above tests pass.

The user explicitly requested access only to a final APK. Therefore, do not publish test APKs, partial libraries or unfinished mod packages. Keep all intermediate outputs private until the release gate passes.
