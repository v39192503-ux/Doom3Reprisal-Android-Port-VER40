# Porting status — Doom 3 Reprisal 1.8.0

Updated: 2026-12-22

## Target and source lineage
- Mod: Doom 3 Reprisal 1.8.0 Modding Kit.
- Android host source: glKarin/com.n0n3m4.diii4a.
- Exact pinned Android host tag: v1.1.0harmattan73.
- Host tag commit: ce49510f3b0c04969eab8ebe8238416e84e4f0bb.
- Android packaging SDK: glKarin/idtech4amm_doom3_sdk.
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

## ARM64 game-library build and v73 alignment
- Termux ARM64 Clang successfully compiled the Reprisal idlib and all game translation units against the isolated v73-aligned source tree.
- The build completed its link step and generated a 4.9 MiB ELF64 AArch64 libgame.so at build-reprisal/build/Release/arm64-v8a/libgame.so.
- SHA-256 of this compile-stage library: a2aefe5b58fd14595f879cd1f769942d5e15697558d2efd840cfb6c3d0df5043.
- The library exports GetGameAPI, has SONAME libgame.so, and its current undefined dynamic symbols are standard libc/libc++ runtime symbols.
- This artifact is NOT runtime-validated and is not an installable/usable game library. Its RUNPATH currently points into the Termux environment, and the Android host engine has not yet been rebuilt with the Reprisal renderer ABI and implementations. Do not copy it into an APK or distribute it.
- The Reprisal CMake identifier was corrected in the isolated working copy from patch 70 to patch 73; a backup remains at neo-reprisal/CMakeLists.txt.pre-v73.bak. CMake configures and generates successfully and reports 1.1.0harmattan73; generated compiler commands carry _IDTECH4AMM_PATCH=73.
- Game-source compatibility work restored the missing Reprisal idGameEditExt declaration, added optional idCommon extension hooks, corrected case-sensitive Fx.h includes, restored CampaignSkill.h, added Reprisal user-command impulses, and imported the v73 Session.h dependency plus its thread-id typedef.
- The prior invalid conversions involving idMultiModelAF, idChain and idAFAttachment disappeared after the renderer declarations and include dependencies were restored; no unsafe casts were used to hide them.
- The Reprisal-facing game headers currently include compatibility fallbacks for some UI and scaled-scene calls. Those fallbacks do not implement the complete dual-weapon HUD draw-copy, selective helmet HUD redraw, or internal-resolution scene scaling. They are compile-stage scaffolding, not final feature implementations.
- The Reprisal-facing sound interface declares playback-position queries, but the host sound implementation has not yet been ported. The optional common callbacks currently report unsupported.
- The Android host renderer v73 does not yet implement the Reprisal wound/blood projection, decal-surface tracing, torso wound anchoring, corpse burn-rate, mirrored viewmodel, and related model snapshot behavior. Reprisal added these calls to the game-facing virtual interfaces; loading the just-built library against the unmodified host renderer would be ABI-unsafe and can crash or call the wrong virtual methods.
- A renderer directory comparison between the Modding Kit and Android host found 72 differing common renderer files and 7 renderer files present only in the kit. The renderer cannot be replaced wholesale; the required behavior must be ported selectively into the pinned v73 engine and the host engine must be rebuilt with the matching interfaces.
- The Android packaging SDK is a separate checkout on branch android_apk, commit 7ed8b3780f0aa37dd82b25cf0534136a2006ee1c. Its native source tree is only about 13 MiB and retains patch-70 CMake identity, while the pinned v73 engine source is about 177 MiB. The SDK provides the Gradle Android application wrapper; the v73 source checkout currently provides the newer engine source but not that Gradle wrapper. They have not yet been reconciled.
- The pinned host and Reprisal game API version constant is 8. Matching that number alone does not make the renderer, sound, UI, or engine virtual interfaces ABI-compatible.
- The host app is not installed in the current Termux environment, so runtime validation has not yet been possible.

## Current deliverables
- Local data package generation: completed and ZIP-validated.
- Compile-stage ARM64 game library: linked successfully, retained locally only; explicitly not approved for runtime or release.
- Public repository: https://github.com/v39192503-ux/Doom3Reprisal-Android-Port-VER40
- README and docs record the selected upstream baseline, fork lineage, local asset policy and compatibility blockers.
- Original Modding Kit and Windows release folders are preserved.
- All working source/build clones remain isolated under ~/Doom3Reprisal-Android-Work/.

## Release gate — do not distribute before all pass
1. Port Reprisal renderer/game/engine changes selectively to exact v73, preserving the engine/game ABI.
2. Reconcile the v73 engine source with the Android Gradle packaging project and use the correct Android NDK/toolchain.
3. Build both the matching host engine and ARM64 game component, with no Termux RUNPATH or unresolved non-system symbols.
4. Link/load the component in the Android host using its documented mod library mechanism.
5. Package the mod data in the correct host filesystem layout without retail game archives.
6. Install on a real Android device and verify startup, campaign/map loading, renderer/gore, saves, input, audio and stability.
7. Produce SHA-256 checksums and publish the APK only after the above tests pass.

The user explicitly requested access only to a final APK. Therefore, do not publish test APKs, partial libraries or unfinished mod packages. Keep all intermediate outputs private until the release gate passes.
