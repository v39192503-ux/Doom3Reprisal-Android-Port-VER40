#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
ROOT="${ROOT:-$HOME/Doom3Reprisal-Android-Work}"
JOBS="${JOBS:-2}"
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
KEYDIR="${KEYDIR:-$HOME/.config/ver40-reprisal}"

for d in "$ROOT/build-v73-host-android" "$ROOT/build-reprisal" "$ROOT/build-q3e-loader"; do
  [[ -f "$d/CMakeCache.txt" ]] || { echo "Missing configured CMake directory: $d" >&2; exit 2; }
done
for c in cmake patchelf apksigner aapt2 llvm-readelf; do command -v "$c" >/dev/null || { echo "Missing tool: $c" >&2; exit 2; }; done
[[ -f "$KEYDIR/release.keystore" && -f "$KEYDIR/signing.env" ]] || { echo "Project signing key not found; refusing to create a new key." >&2; exit 2; }

cmake --build "$ROOT/build-v73-host-android" --target doom3 -j"$JOBS"
cmake --build "$ROOT/build-reprisal" --target game -j"$JOBS"
cmake --build "$ROOT/build-q3e-loader" --target q3eloader -j"$JOBS"

LIB="$ROOT/idTech4A/Q3E/libs/arm64-v8a"
mkdir -p "$LIB"
find_one() { find "$1" -type f -name "$2" -print -quit; }
cp "$(find_one "$ROOT/build-v73-host-android" libdoom3.so)" "$LIB/libdoom3.so"
cp "$(find_one "$ROOT/build-reprisal" libgame.so)" "$LIB/libgame.so"
cp "$(find_one "$ROOT/build-q3e-loader" libq3eloader.so)" "$LIB/libq3eloader.so"
cp "$(find_one "$ROOT/build-q3e-loader" libq3e_bt.so)" "$LIB/libq3e_bt.so"
cp "$PREFIX/lib/libc++_shared.so" "$LIB/libc++_shared.so"
cp "$PREFIX/lib/libzstd.so" "$LIB/libzstd.so"
patchelf --set-soname libzstd.so "$LIB/libzstd.so"
if llvm-readelf -d "$LIB/libq3eloader.so" | grep -q 'libz.so.1'; then patchelf --replace-needed libz.so.1 libz.so "$LIB/libq3eloader.so"; fi
if llvm-readelf -d "$LIB/libq3eloader.so" | grep -q 'libzstd.so.1'; then patchelf --replace-needed libzstd.so.1 libzstd.so "$LIB/libq3eloader.so"; fi
for f in "$LIB"/*.so; do patchelf --remove-rpath "$f" 2>/dev/null || true; done
rm -f "$LIB/libVkLayer_khronos_validation.so" "$LIB/libavcodec.so" "$LIB/libavdevice.so" "$LIB/libavfilter.so" "$LIB/libavformat.so" "$LIB/libavutil.so" "$LIB/libswresample.so" "$LIB/libswscale.so"

export JAVA_HOME="$PREFIX/lib/jvm/java-17-openjdk"
export PATH="$JAVA_HOME/bin:$PREFIX/bin:$PATH"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/android-sdk}"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
cd "$ROOT/idTech4A"
bash ./gradlew --no-daemon :idTech4Amm:assembleRelease -Pabifilters=arm64-v8a -PproductFlavor=idtech -Pandroid.aapt2FromMavenOverride="$PREFIX/bin/aapt2"
UNSIGNED="$ROOT/idTech4A/idTech4Amm/build/outputs/apk/release/idTech4Amm-release-unsigned.apk"
OUT="$ROOT/Release/Doom3Reprisal-Android-v1.8.0-arm64-v8a.apk"
mkdir -p "$ROOT/Release"
# signing.env must export VER40_KEY_PASS; it is never written to the repository.
source "$KEYDIR/signing.env"
apksigner sign --ks "$KEYDIR/release.keystore" --ks-key-alias ver40-reprisal --ks-pass env:VER40_KEY_PASS --key-pass env:VER40_KEY_PASS --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled true --out "$OUT" "$UNSIGNED"
bash "$ROOT/repo/scripts/verify-release.sh" "$OUT"
sha256sum "$OUT"
