# Build and update procedure

Use this checklist for every future Reprisal update. Never skip compatibility review when the mod or Android host changes version.

## 1. Preserve inputs
1. Keep a clean copy of the new Reprisal Modding Kit.
2. Keep the matching Windows release separately.
3. Keep the original DOOM 3 base directory outside Git.
4. Make a dated backup of the previous source tree, patches and known-good outputs.
5. Record upstream URLs, release tags, commit IDs, file hashes and tool versions.

## 2. Generate player-local data
From a disposable working copy of Doom3Reprisal/source, run:

    python3 build_assets.py --game-base "/path/to/DOOM3/base"

The builder creates reprisal_local.pk4 and reprisal.pk4 in the parent Reprisal directory. It reads the player's original archives.

Never commit or upload pak000.pk4 through pak008.pk4, doomkey, xpkey, reprisal_local.pk4, BFG/RoE retail data, saves or private configs.

## 3. Update source baselines
1. Fetch the exact Android host release (currently v1.1.0harmattan73).
2. Fetch the new Reprisal Modding Kit.
3. Identify the dhewm3 base commit used by that release.
4. Compare new Reprisal source with its dhewm3 base to isolate intentional changes.
5. Compare those changes against the new Android host.
6. Do not copy the complete Windows/dhewm3 tree over the Android tree.
7. Resolve renderer, filesystem, game ABI, platform and build-system changes deliberately.
8. Keep logical port changes in small commits and record every conflict.

## 4. Build and validate
- Build only against the exact Android host revision and its supported NDK/toolchain.
- Build ARM64 first; add other ABIs only after ARM64 works.
- Preserve Android host renderer, JNI boundary, filesystem conventions and dynamic-library loading contract.
- Keep compiler output and build configuration as logs/artifacts.
- Test on a real Android device with the player's own DOOM 3 data.
- Verify startup, campaign/map loading, renderer, gore, audio, controls, saves, reloads and stability.
- A successful compile is not a successful port; runtime tests are required.

## 5. Publish
Only publish after validation. Suggested layout:

    vX.Y.Z-android/
      README-ANDROID.md
      SHA256SUMS.txt
      lib/arm64-v8a/
      mod/

Do not include commercial DOOM 3 data or generated reprisal_local.pk4. State host app version, ABI, install path, known issues and test device. Attach build logs and source commit references.

## 6. Future update checklist
- [ ] Back up source, patches, build config and known-good binaries.
- [ ] Record new Reprisal and Android host tags/commits.
- [ ] Generate source diff against correct dhewm3 base.
- [ ] Rebase port changes selectively; review conflicts.
- [ ] Regenerate local assets using player's own base files.
- [ ] Build ARM64 and inspect symbols/dependencies.
- [ ] Install into exact host app and run full test checklist.
- [ ] Generate SHA-256 checksums.
- [ ] Update status/changelog and publish only verified outputs.


## Current pinned ARM64 integration

Pinned inputs:

- Host: `glKarin/com.n0n3m4.diii4a`, tag `v1.1.0harmattan73`, commit `ce49510f3b0c04969eab8ebe8238416e84e4f0bb`.
- SDK wrapper: `glKarin/idtech4amm_doom3_sdk`, branch `android_apk`, commit `7ed8b3780f0aa37dd82b25cf0534136a2006ee1c`.
- Reprisal source: 1.8.0 Modding Kit.

Apply the host integration patch from the idTech4A checkout root:

```bash
patch -p1 < /path/to/repo/patches/idtech4a-v73-reprisal.patch
```

After overlaying the Reprisal 1.8.0 game source into the Android game build tree, apply the v73 ABI patch from that tree's root:

```bash
patch -p1 < /path/to/repo/patches/reprisal-sdk-v73-abi.patch
```

The SDK patch is mandatory; changing only the v70 patch-number macro does not align C++ virtual interfaces. See [ABI compatibility](ABI_COMPATIBILITY.md). Both patch files were applied to clean source worktrees successfully.

## Configured Termux repeat build

The current local worktree is `~/Doom3Reprisal-Android-Work/` and contains `build-v73-host-android/`, `build-reprisal/` and `build-q3e-loader/` CMake caches. Once those caches are configured, run:

```bash
repo/scripts/build-local-termux.sh
```

The helper rebuilds the host `doom3` target, Reprisal `game` target and Q3E `q3eloader`, stages the required ARM64 libraries without RPATH/RUNPATH, assembles the Gradle release APK and signs it using the existing local key. It is a repeat-build helper for this configured Termux worktree, not a fresh-machine Android SDK bootstrapper. It expects Java 17, CMake, Termux Clang, `patchelf`, `llvm-readelf`, `aapt2`, `apksigner`, `libzstd` and the configured build directories.

Verify a candidate with:

```bash
repo/scripts/verify-release.sh Release/Doom3Reprisal-Android-v1.8.0-arm64-v8a.apk
```

The verifier checks APK integrity/signature, package ID/version, required ARM64 libraries, absence of other ABIs and absence of retail/base/Reprisal PK4 data.

## Android runtime data layout

The app expects `/storage/emulated/0/diii4a/doom3/base/` for the player's original archives and `/storage/emulated/0/diii4a/doom3/Doom3Reprisal/` for `reprisal.pk4` and the locally generated `reprisal_local.pk4`. The launcher sets `fs_game=Doom3Reprisal` and `fs_devpath` to `/storage/emulated/0/diii4a/doom3`. See [Android data layout](ANDROID_DATA_LAYOUT.md). Never package or upload the player's base archives or `reprisal_local.pk4`.

## Signing continuity

The package ID is `com.ver40games.doom3reprisal`; keep it stable. Future updates must reuse the same project keystore and alias. See [release signing](RELEASE_SIGNING.md). A successful signature or native build does not prove runtime compatibility. The current signed local candidate has not been installed or tested in-game; do not publish it until the renderer/audio/UI release gates pass.
