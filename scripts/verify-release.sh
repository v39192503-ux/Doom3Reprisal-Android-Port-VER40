#!/usr/bin/env bash
set -euo pipefail
APK="${1:?Usage: verify-release.sh path/to/app.apk}"
APKSIGNER="${APKSIGNER:-$(command -v apksigner || true)}"
AAPT2="${AAPT2:-$(command -v aapt2 || true)}"
[[ -f "$APK" ]] || { echo "APK not found: $APK" >&2; exit 2; }
[[ -n "$APKSIGNER" && -x "$APKSIGNER" ]] || { echo "apksigner not found; set APKSIGNER." >&2; exit 2; }
[[ -n "$AAPT2" && -x "$AAPT2" ]] || { echo "aapt2 not found; set AAPT2." >&2; exit 2; }
command -v unzip >/dev/null
command -v sha256sum >/dev/null

unzip -t "$APK" >/dev/null
"$APKSIGNER" verify --verbose "$APK"
BADGING=$("$AAPT2" dump badging "$APK")
printf '%s
' "$BADGING" | grep -F "name='com.ver40games.doom3reprisal'" >/dev/null
printf '%s
' "$BADGING" | grep -F "versionName='1.8.0'" >/dev/null
LIST=$(unzip -Z1 "$APK")
for lib in libdoom3.so libgame.so libq3eloader.so libq3e_bt.so libc++_shared.so libzstd.so; do
  printf '%s
' "$LIST" | grep -Fx "lib/arm64-v8a/$lib" >/dev/null || { echo "Missing native library: $lib" >&2; exit 1; }
done
if printf '%s
' "$LIST" | grep -Eq '^lib/(armeabi-v7a|x86|x86_64)/'; then echo "Unexpected non-ARM64 ABI in APK" >&2; exit 1; fi
if printf '%s
' "$LIST" | grep -Eiq '(^|/)(pak00[0-8]\.pk4|reprisal\.pk4|reprisal_local\.pk4|doomkey|xpkey)$'; then echo "Retail-derived game data found inside APK" >&2; exit 1; fi
if printf '%s
' "$LIST" | grep -Eq 'lib(avcodec|avdevice|avfilter|avformat|avutil|swresample|swscale)\.so$'; then echo "Unexpected FFmpeg library in dedicated Doom3 package" >&2; exit 1; fi
printf '%s
' "APK verification passed: $APK"
sha256sum "$APK"
