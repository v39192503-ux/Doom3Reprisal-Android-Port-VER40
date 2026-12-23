# Porting status — Doom 3 Reprisal 1.8.0

Updated: 2026-12-22

## Target
- Mod: Doom 3 Reprisal 1.8.0 Modding Kit.
- Android host: glKarin/com.n0n3m4.diii4a, tag v1.1.0harmattan73.
- Target ABI: Android ARM64 (arm64-v8a).
- Original engine base: modified dhewm3 1.5.5.
- dhewm3 comparison base: 455b88e8dff2be822f08eb498f51b383e851fa38.

## Confirmed inputs
- User supplied DOOM 3 base directory: Doom 3 (2004) Data/diii4a/doom3/base/.
- pak000.pk4 through pak008.pk4 are present.
- Modding Kit includes Doom3Reprisal/source/ and build scripts.
- Windows x64 package includes Doom3Reprisal/reprisal.pk4 (about 94 MiB).

## Data generation completed locally
- Installed the Termux Python Pillow dependency.
- Copied the Modding Kit source to an isolated working directory; original source kit was not modified.
- Ran build_assets.py with the supplied original DOOM 3 base directory.
- Generated reprisal.pk4: 97,769,430 bytes, 668 ZIP entries; ZIP integrity test passed.
- Generated reprisal_local.pk4: 29,508,205 bytes, 301 ZIP entries; ZIP integrity test passed.
- Both generated packages remain local and are not uploaded because reprisal_local.pk4 contains data derived from the player's commercial DOOM 3 archives.
- Local SHA-256 values are recorded in LOCAL_BUILD_MANIFEST.txt in the private working directory only.

## Technical findings
1. Reprisal is not data-only. It uses HARDLINK_GAME=ON and builds a custom dhewm3 executable while changing engine and game systems.
2. Compared with upstream dhewm3 1.5.5, the kit has 156 modified files and 53 new files.
3. Engine changes include renderer/wound types and functions, gore/dismemberment rendering, filesystem/load-order behavior, physics/gameplay and HUD/UI changes.
4. SDK checkout used for the first test identified itself as 1.1.0harmattan70, while the requested host is v73. Exact ABI compatibility must be checked.
5. First ARM64 Termux test compiled the SDK idlib static library. The game target failed due to missing Reprisal renderer types and dhewm3-vs-Android-SDK API/type mismatches. No usable libgame.so was produced.
6. Three-way comparison against v73 found 147 conflicted files and 471 conflict hunks; only 4 changed files merged cleanly and 5 changed files were absent from the target. Blind overlay is unsafe.

## Current deliverables
- Local data package generation: completed and ZIP-validated.
- No verified Android native library.
- No standalone APK.
- No Android-ready mod release published.
- Work is isolated under ~/Doom3Reprisal-Android-Work/.
- Original Modding Kit and Windows release folders are preserved.

## Remaining blockers
1. Port Reprisal renderer/game/engine changes selectively to exact v73.
2. Build ARM64 native components with the v73 toolchain and ABI.
3. Test generated local data plus Reprisal package in the actual Android host app.
4. Verify startup, map loading, renderer/gore, saves, input, audio and stability.
5. Only then tag and publish a release with hashes and test notes.
