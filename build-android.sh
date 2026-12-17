#!/usr/bin/env bash
# Builds libchewing_capi.so (Android: arm64-v8a, armeabi-v7a, x86_64) and the
# dictionary files from the unmodified libchewing v0.12.0 source in ./libchewing,
# the same way the TikiTiki Android app builds them.
#
# TikiTiki 안드로이드 앱이 쓰는 것과 같은 방법으로, ./libchewing에 있는 고치지 않은
# libchewing v0.12.0 소스에서 libchewing_capi.so(arm64-v8a, armeabi-v7a, x86_64)와
# 사전 파일을 만들어요.
#
# Needs / 필요한 것:
#   - Rust (rustup) with targets aarch64-linux-android, armv7-linux-androideabi, x86_64-linux-android
#   - cargo-ndk (cargo install cargo-ndk)
#   - Android NDK, path in ANDROID_NDK_HOME
#
# Output / 결과: ./out/jniLibs/<abi>/libchewing_capi.so, ./out/dict/*.dat
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$HERE/libchewing"
OUT="$HERE/out"
API=26   # the app's minSdk / 앱의 minSdk
: "${ANDROID_NDK_HOME:?set ANDROID_NDK_HOME to your Android NDK (we use 30.0.16248370)}"

mkdir -p "$OUT/dict"

# Dictionaries (built on the host) / 사전(이 컴퓨터에서 만들어요)
( cd "$SRC" && cargo build -q --release -p chewing-cli )
for t in word tsi alt mini; do
  "$SRC/target/release/chewing-cli" init --csv "$SRC/data/dict/chewing/$t.csv" "$OUT/dict/$t.dat" >/dev/null
done
cp "$SRC/data/misc/"*.dat "$OUT/dict/" 2>/dev/null || true

# Android shared library / 안드로이드 공유 라이브러리
( cd "$SRC" && cargo ndk -t arm64-v8a -t armeabi-v7a -t x86_64 -P "$API" \
    rustc -q --release -p chewing_capi --crate-type cdylib )
for t in "arm64-v8a:aarch64-linux-android" "armeabi-v7a:armv7-linux-androideabi" "x86_64:x86_64-linux-android"; do
  IFS=: read -r ABI TRIPLE <<<"$t"
  mkdir -p "$OUT/jniLibs/$ABI"
  cp "$SRC/target/$TRIPLE/release/libchewing_capi.so" "$OUT/jniLibs/$ABI/"
done

echo "Done / 만들었어요: $OUT"
ls -la "$OUT"/jniLibs/* "$OUT/dict"
