# Release signing and update continuity

The Android package is signed locally with a project-specific key. The keystore and password are private build material and must never be committed or uploaded to GitHub.

## Local key location

- Keystore: `$HOME/.config/ver40-reprisal/release.keystore`
- Environment file: `$HOME/.config/ver40-reprisal/signing.env` (permissions should be `600`)
- Alias: `ver40-reprisal`

The environment file contains the signing password; do not copy its contents into logs, documentation, scripts or Git. The build script sources it only at signing time.

## Update rule

Every future APK update must use the same keystore and alias. Do not generate a replacement key for an ordinary version update. If the key is lost, Android will not accept the new APK as an in-place update of the installed package.

Back up the keystore and its password separately to secure encrypted storage controlled by the project owner. Do not store the only backup in shared Downloads or in this repository.

## Verification

After signing, run:

```bash
apksigner verify --verbose --print-certs Release/Doom3Reprisal-Android-v1.8.0-arm64-v8a.apk
scripts/verify-release.sh Release/Doom3Reprisal-Android-v1.8.0-arm64-v8a.apk
```

A valid signature is not proof of runtime compatibility. Do not publish a GitHub Release until installation and in-game validation have passed.
