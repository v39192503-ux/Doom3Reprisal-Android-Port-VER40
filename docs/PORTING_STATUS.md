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
- SHA-256 of the current raw CMake libdoom3.so: 2c1cb65de169d6b506a30baad234838556a739b9522b7c6a2ad1257c93405af7.
- The Reprisal game target compiled and linked successfully as build-reprisal/build/Release/arm64-v8a/libgame.so (4.9 MiB).
- SHA-256 of the current raw CMake libgame.so, rebuilt against v73 headers: 2725372894a4aba56e1f900594b72c7e46e972c923fbc3307127043aca3a33c6.
- Both artifacts are ELF AArch64 shared libraries. libgame.so exports GetGameAPI and has only standard libc/libc++ runtime undefined dynamic symbols.
- Raw CMake outputs retain a Termux RUNPATH (`/data/data/com.termux/files/usr/lib`). The staged copies under `idTech4A/Q3E/libs/arm64-v8a` have their RPATH/RUNPATH removed with `patchelf`; those cleaned copies are what the local APK packages. This packaging cleanup does not replace runtime loading validation.
- The game-facing renderer, model, sound, common, usercmd and UI headers were aligned to the pinned v73 host headers. A comparison confirms matching virtual-method order for idRenderWorld, idRenderModel, idSoundEmitter, idSoundSystem, idCommon and idUserInterface.
- The v73 host engine was rebuilt using the same shared headers, so the new Reprisal extension slots are present in the engine and game library. The game library is no longer intended to load against the unmodified host binary.
- The Reprisal CMake identifier was corrected in the isolated working copy from patch 70 to patch 73; a backup remains at neo-reprisal/CMakeLists.txt.pre-v73.bak. CMake reports 1.1.0harmattan73 and generated game compile commands carry _IDTECH4AMM_PATCH=73.
- Game-source compatibility work restored idGameEditExt, optional idCommon hooks, case-sensitive Fx.h includes, CampaignSkill.h, Reprisal command impulses, v73 Session.h and the v73 thread-id typedef.
- The earlier invalid conversions involving idMultiModelAF, idChain and idAFAttachment disappeared after the renderer declarations and include dependencies were restored; no unsafe casts were used to hide them.
- The host renderer extension methods currently have safe fallback implementations: blood projection returns false, blood filtering does nothing, corpse burn rate returns zero, and torso wound anchoring returns false. This preserves interface compatibility but does not implement Reprisal gore, dismemberment, burn interiors or wound geometry.
- TraceDecalSurface currently falls back to the host world trace. BeginScaledScene returns false. UI draw-copy is disabled and filtered child redraw currently falls back to a full redraw. PlaybackMilliseconds currently returns zero; the host sound playback-time implementation remains to be ported. Optional common callbacks report unsupported.
- The Reprisal renderer source contains a substantial Model_wounds.cpp implementation (about 95 KiB) and related MD5 mesh partition/cap changes. These have not yet been integrated into the v73 renderer. The next major engine task is to port those model structures, parsing, snapshots, blood remapping, wound anchoring, burn shapes and render-world dispatch into the pinned host source.
- A renderer directory comparison between the Modding Kit and Android host found 72 differing common renderer files and 7 renderer files present only in the kit. The renderer cannot be replaced wholesale; the required behavior must be ported selectively.
- The Android packaging SDK is a separate checkout on branch `android_apk`, commit `7ed8b3780f0aa37dd82b25cf0534136a2006ee1c`. It originally carried patch-70 engine headers. The new v73 ABI patch upgrades the Reprisal game build tree to the pinned host headers/idlib while retaining the SDK Gradle application wrapper; the host and game module now compile against matching v73 interfaces.
- The host and Reprisal game API version constant is 8. Matching this constant alone does not complete the renderer, sound, UI or packaging integration.
- The host app is not installed in the current Termux environment, so runtime validation has not yet been possible.

## Current deliverables
- Local data package generation: completed and ZIP-validated.
- ARM64 host engine and Reprisal game libraries: linked successfully. Raw CMake outputs retain Termux RUNPATH; staged copies inside the APK have no RPATH/RUNPATH. Loading through the Android app remains unverified.
- Local signed ARM64 APK candidate: assembled and signature-verified, but not installed, not public and not release-ready.
- Public repository: https://github.com/v39192503-ux/Doom3Reprisal-Android-Port-VER40
- README and docs record the selected upstream baseline, fork lineage, local asset policy and compatibility blockers.
- Original Modding Kit and Windows release folders are preserved.
- All working source/build clones remain isolated under ~/Doom3Reprisal-Android-Work/.

## Release gate — do not distribute before all pass
1. Integrate the real Reprisal renderer/MD5 wound, blood, burn and dismemberment implementations into v73; remove the temporary fallbacks.
2. Implement playback-time audio queries and complete Reprisal HUD/scene-scaling behavior.
3. Replace the Termux-specific native build setup with a reproducible Android NDK/toolchain build.
4. Install through the device Package Installer and verify that the Android app linker namespace loads `libdoom3.so` and `libgame.so` together.
5. Package the mod data in the correct host filesystem layout without retail game archives.
6. Install on a real Android device and verify startup, campaign/map loading, renderer/gore, saves, input, audio and stability.
7. Produce SHA-256 checksums and publish the APK only after the above tests pass.

The user explicitly requested access only to a final APK. Therefore, do not publish test APKs, partial libraries or unfinished mod packages. Keep all intermediate outputs private until the release gate passes.


## 2026-12-22 update — v73 ABI alignment and local APK packaging

- Replaced the Reprisal game build tree's common engine-facing headers and idlib sources with the exact pinned v73 host versions. The SDK compatibility patch applies cleanly to a fresh v70-based Reprisal build tree; key files compare byte-for-byte after application.
- Rebuilt `libgame.so` against those v73 headers. The common virtual declarations across renderer, sound, UI, framework, sys, collision and idlib headers now have no remaining differences. `game/Game.h` matches the host; `idGameEditExt` remains a derived Reprisal-only extension.
- Added the v73 `framework/Game.h` wrapper plus Reprisal `idGameEditExt`, restored `idLangDict::GetGuiString` as a non-virtual compatibility helper, and changed Reprisal build-date macros to `__DATE__`/`__TIME__`.
- The launcher now exposes only DOOM 3, defaults to `Doom3Reprisal`, sets `fs_game=Doom3Reprisal`, and sets `fs_devpath` to the game data root. This matches the Reprisal filesystem lookup under `fs_devpath/Doom3Reprisal/`.
- Prepared the local data tree at `/storage/emulated/0/diii4a/doom3/`: the original `base/` archives remain external, while `Doom3Reprisal/` contains `reprisal.pk4` and `reprisal_local.pk4`. The generated `reprisal.pk4` payload matches all 668 entries of the Windows 1.8.0 pack by filename, uncompressed size and CRC.
- Built the ARM64 Q3E loader and staged `libdoom3.so`, `libgame.so`, `libq3eloader.so`, `libq3e_bt.so`, `libc++_shared.so` and `libzstd.so`. The staged shared libraries have no RPATH/RUNPATH. Unused FFmpeg and Vulkan validation libraries are excluded from this dedicated DOOM 3 package.
- Assembled and signed a local APK candidate: package `com.ver40games.doom3reprisal`, label `DOOM 3 Reprisal`, version `1.8.0` / code `18000`, ARM64 only. Signature verification passes v1, v2 and v3. The APK contains no base PK4 archives, `reprisal.pk4`, `reprisal_local.pk4`, `doomkey` or `xpkey`.
- Local candidate SHA-256: `68634c8a7d014db6100888ebc55d10592853409a084a1d4374cfeca74eef9b4f`. It remains private and is not a GitHub Release.
- SHA-256 of staged, RPATH-cleaned `libdoom3.so`: `9e06a974f1c9777868af11a2ceccb06f3181d956daab9764a989d780902a5619`.
- SHA-256 of staged, RPATH-cleaned `libgame.so`: `a7e6875c69ecf4286d5eaa6346eb473871a7a3fb296ac9ec7888e1d9f6f21e2d`.
- `libq3e_bt.so`, `libq3eloader.so` and `libgame.so` passed a Termux `dlopen` smoke check. `libdoom3.so` depends on Android's public `libOpenSLES.so`; Termux's linker namespace does not expose that system library, so a Termux-side `dlopen` failure is not an app-runtime result.
- Installation remains blocked: `pm install` from the Termux shell fails in Xiaomi's `XSpaceManagerServiceImpl.getUsers` permission path. `pm path com.ver40games.doom3reprisal` returns no installed package. No in-game runtime test has been completed.

### Remaining release blockers

The renderer still contains compatibility fallbacks documented above: blood projection/filtering, burn rate, torso wound anchoring, scaled scene, filtered UI redraw and playback-time audio are not fully implemented. The presence of `Model_wounds.cpp` in the source tree does not mean the full wound/dismemberment pipeline is wired into the v73 renderer. The local APK is therefore a signed integration candidate, not a playable release. Complete the renderer/audio/UI behavior, install through an authorized device Package Installer flow, and test campaign/maps, effects, audio, touch input, saves and stability before publication.
