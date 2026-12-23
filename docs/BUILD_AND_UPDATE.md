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
