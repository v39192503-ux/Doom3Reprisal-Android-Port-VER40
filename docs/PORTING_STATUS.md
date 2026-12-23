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

## ARM64 native build and v73 ABI alignment
- Termux Clang targets aarch64-unknown-linux-android24. The v73 engine CMake project configured with Android ARM64, API level 35, OpenGLES3 and OpenSLES; OpenAL was disabled because the local environment has no Oboe backend.
- The host engine target compiled and linked successfully as build-v73-host-android/libdoom3.so (6.9 MiB).
- SHA-256 of libdoom3.so: 0c2f0930641a5ac546d9de07215adcc07136d53f0f9527ceac938681ab483104.
- The Reprisal game target compiled and linked successfully as build-reprisal/build/Release/arm64-v8a/libgame.so (4.9 MiB).
- SHA-256 of the current libgame.so: 4c75829f3c16ec5b2d5ba575d45bf35b662289ce4c379a994c850e7c2a5df62f.
- Both artifacts are ELF AArch64 shared libraries. libgame.so exports GetGameAPI and has only standard libc/libc++ runtime undefined dynamic symbols.
- Both artifacts currently contain a Termux RUNPATH (/data/data/com.termux/files/usr/lib). They are local compile outputs only; remove the RUNPATH through the proper Android packaging build and verify all dependencies before bundling. Neither library is an APK or has been runtime-tested.
- The game-facing renderer, model, sound, common, usercmd and UI headers were aligned to the pinned v73 host headers. A comparison confirms matching virtual-method order for idRenderWorld, idRenderModel, idSoundEmitter, idSoundSystem, idCommon and idUserInterface.
- The v73 host engine was rebuilt using the same shared headers, so the new Reprisal extension slots are present in the engine and game library. The game library is no longer intended to load against the unmodified host binary.
- The Reprisal CMake identifier was corrected in the isolated working copy from patch 70 to patch 73; a backup remains at neo-reprisal/CMakeLists.txt.pre-v73.bak. CMake reports 1.1.0harmattan73 and generated game compile commands carry _IDTECH4AMM_PATCH=73.
- Game-source compatibility work restored idGameEditExt, optional idCommon hooks, case-sensitive Fx.h includes, CampaignSkill.h, Reprisal command impulses, v73 Session.h and the v73 thread-id typedef.
- The earlier invalid conversions involving idMultiModelAF, idChain and idAFAttachment disappeared after the renderer declarations and include dependencies were restored; no unsafe casts were used to hide them.
- The host renderer extension methods currently have safe fallback implementations: blood projection returns false, blood filtering does nothing, corpse burn rate returns zero, and torso wound anchoring returns false. This preserves interface compatibility but does not implement Reprisal gore, dismemberment, burn interiors or wound geometry.
- TraceDecalSurface currently falls back to the host world trace. BeginScaledScene returns false. UI draw-copy is disabled and filtered child redraw currently falls back to a full redraw. PlaybackMilliseconds currently returns zero; the host sound playback-time implementation remains to be ported. Optional common callbacks report unsupported.
- The Reprisal renderer source contains a substantial Model_wounds.cpp implementation (about 95 KiB) and related MD5 mesh partition/cap changes. These have not yet been integrated into the v73 renderer. The next major engine task is to port those model structures, parsing, snapshots, blood remapping, wound anchoring, burn shapes and render-world dispatch into the pinned host source.
- A renderer directory comparison between the Modding Kit and Android host found 72 differing common renderer files and 7 renderer files present only in the kit. The renderer cannot be replaced wholesale; the required behavior must be ported selectively.
- The Android packaging SDK is a separate checkout on branch android_apk, commit 7ed8b3780f0aa37dd82b25cf0534136a2006ee1c. Its native source tree is about 13 MiB and retains patch-70 CMake identity, while the pinned v73 engine source is about 177 MiB. The SDK provides the Gradle Android application wrapper; the v73 source checkout provides the newer engine source but not that wrapper. They have not yet been reconciled.
- The host and Reprisal game API version constant is 8. Matching this constant alone does not complete the renderer, sound, UI or packaging integration.
- The host app is not installed in the current Termux environment, so runtime validation has not yet been possible.

## Current deliverables
- Local data package generation: completed and ZIP-validated.
- ARM64 host engine library: linked successfully, local only, RUNPATH still needs packaging cleanup.
- ARM64 Reprisal game library: linked successfully, local only, RUNPATH still needs packaging cleanup.
- Public repository: https://github.com/v39192503-ux/Doom3Reprisal-Android-Port-VER40
- README and docs record the selected upstream baseline, fork lineage, local asset policy and compatibility blockers.
- Original Modding Kit and Windows release folders are preserved.
- All working source/build clones remain isolated under ~/Doom3Reprisal-Android-Work/.

## Release gate — do not distribute before all pass
1. Integrate the real Reprisal renderer/MD5 wound, blood, burn and dismemberment implementations into v73; remove the temporary fallbacks.
2. Implement playback-time audio queries and complete Reprisal HUD/scene-scaling behavior.
3. Reconcile the v73 engine source with the Android Gradle packaging project and use the correct Android NDK/toolchain.
4. Produce both shared libraries without Termux RUNPATH, verify dependencies, and validate engine/game loading.
5. Package the mod data in the correct host filesystem layout without retail game archives.
6. Install on a real Android device and verify startup, campaign/map loading, renderer/gore, saves, input, audio and stability.
7. Produce SHA-256 checksums and publish the APK only after the above tests pass.

The user explicitly requested access only to a final APK. Therefore, do not publish test APKs, partial libraries or unfinished mod packages. Keep all intermediate outputs private until the release gate passes.
