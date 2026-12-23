# Porting status — Doom 3 Reprisal 1.8.0

Updated: 2026-12-22

## Target
- Mod: Doom 3 Reprisal 1.8.0 Modding Kit.
- Android host: glKarin/com.n0n3m4.diii4a, tag v1.1.0harmattan73.
- Target ABI: Android ARM64 (arm64-v8a).
- Original engine base: modified dhewm3 1.5.5.
- dhewm3 comparison base: 455b88e8dff2be822f08eb498f51b383e851fa38.

## Confirmed inputs and local data
- User supplied DOOM 3 base directory: Doom 3 (2004) Data/diii4a/doom3/base/.
- pak000.pk4 through pak008.pk4 are present.
- Modding Kit includes Doom3Reprisal/source/ and build scripts.
- Windows x64 package includes Doom3Reprisal/reprisal.pk4 (about 94 MiB).
- build_assets.py ran against the user's base directory in an isolated copy.
- Generated reprisal.pk4: 97,769,430 bytes, 668 ZIP entries; integrity test passed.
- Generated reprisal_local.pk4: 29,508,205 bytes, 301 ZIP entries; integrity test passed.
- Both packages are retained locally under the private work tree and Android Download work folder. They are intentionally not uploaded because the local package derives from retail DOOM 3 data.

## Source compatibility analysis
1. Reprisal is not data-only. It uses HARDLINK_GAME=ON and builds a custom dhewm3 executable while changing engine and game systems.
2. Compared with upstream dhewm3 1.5.5, the kit has 156 modified files and 53 new files.
3. Engine changes include renderer/wound types and functions, gore/dismemberment rendering, filesystem/load-order behavior, physics/gameplay and HUD/UI changes.
4. Three-way comparison against v73 found 147 conflicted files and 471 conflict hunks; only 4 changed files merged cleanly and 5 changed files were absent from the target. Blind overlay is unsafe.

## ARM64 build attempts
- Termux native ARM64 Clang compiled the idlib static library.
- Game target did not compile. The compiler reported missing Reprisal renderer API (modelWoundType_t, idRenderWorld::PERMANENT_DECAL) and class/API compatibility errors in the legacy game code (idMultiModelAF, idChain, idAFAttachment conversions and idClip::Link signatures).
- Inspection of the attempted build CMake configuration found IDTECH4AMM_ENGINE_PATCH 70 / 1.1.0harmattan70, while the requested host tree is v73. This mismatch must be corrected, but correcting the patch number alone will not resolve the missing renderer API or broader source conflicts.
- No usable libgame.so was produced.
- No standalone APK or installable Android package has been produced.
- The host app is not installed in this Termux environment, so runtime validation has not yet been possible.

## Current deliverables
- Local data package generation: completed and ZIP-validated.
- Public repository: https://github.com/v39192503-ux/Doom3Reprisal-Android-Port-VER40
- Documentation is tracked in README.md and docs/.
- Original Modding Kit and Windows release folders are preserved.
- All working source/build clones remain isolated under ~/Doom3Reprisal-Android-Work/.

## Release gate — do not distribute before all pass
1. Port Reprisal renderer/game/engine changes selectively to exact v73.
2. Build the ARM64 native component using the exact v73 toolchain and ABI.
3. Link/load the component in the Android host using its documented mod library mechanism.
4. Package the mod data in the correct host filesystem layout without retail game archives.
5. Install on a real Android device and verify startup, campaign/map loading, renderer/gore, saves, input, audio and stability.
6. Produce SHA-256 checksums and publish the APK only after the above tests pass.

The user explicitly requested access only to a final APK. Therefore, do not publish test APKs, partial libraries or unfinished mod packages. Keep all intermediate outputs private until the release gate passes.
