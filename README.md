# tikitiki-libchewing

TikiTiki(티키티키) 안드로이드 키보드 앱에 들어간 [libchewing](https://github.com/chewing/libchewing) 소스와 빌드 방법이에요.
Source and build instructions for the [libchewing](https://github.com/chewing/libchewing) library shipped in the TikiTiki Android keyboard app. English below.

## 한국어

### 무엇이 들어 있나요
- `libchewing/`: libchewing **v0.12.0**(커밋 `05ae6bcb9309c466a1b32d69c146bc583be04747`) 소스를 고치지 않은 그대로 넣었어요. 사전 원본 `libchewing/data/`는 하위 모듈 libchewing-data **v2026.3.22**(커밋 `c44e81aef24b06f1509f19e1be54c99812d0c43f`)예요.
- `build-android.sh`: 앱과 같은 방법으로 `libchewing_capi.so`와 사전 파일(`*.dat`)을 만드는 스크립트예요.
- `LICENSE`: GNU LGPL 2.1 원문이에요(libchewing의 `COPYING`과 같아요).

### 어느 앱에 들어갔나요
- 앱: TikiTiki(티키티키), Google Play 패키지 `com.sunshower.translatekeyboard`
- 버전: 1.0.0(versionCode 66)부터
- 쓰는 곳: 대만 주음(注音) 입력의 번체 변환
- 들어간 모양: 고치지 않은 libchewing을 따로 된 공유 라이브러리 `lib/<abi>/libchewing_capi.so`로 넣었어요. 앱은 libchewing의 C API(`libchewing/capi/include/chewing.h`)로만 이 라이브러리를 불러요. 사전(`tsi.dat`, `word.dat` 등)은 Play 애셋 팩 `chewing_dict`로 내려받아요.

### 빌드에 쓴 도구
| 도구 | 버전 |
|---|---|
| Rust | 1.100.0 (libchewing 최소 1.88.0) |
| cargo-ndk | 4.1.2 |
| Android NDK | 30.0.16248370 |
| Android API 수준 | 26 (앱의 minSdk) |
| ABI | arm64-v8a, armeabi-v7a, x86_64 |

### 직접 빌드하기
```sh
rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android
cargo install cargo-ndk
export ANDROID_NDK_HOME=/path/to/android-ndk   # 예: $ANDROID_HOME/ndk/30.0.16248370
./build-android.sh
```
결과는 `out/jniLibs/<abi>/libchewing_capi.so`와 `out/dict/*.dat`에 생겨요. 앱에 넣을 때는 NDK의 `llvm-strip`으로 디버그 기호를 지워요.

### 직접 만든 라이브러리로 바꿔 끼우기
1. libchewing을 원하는 대로 고친 뒤 위 방법으로 빌드해요. C API가 v0.12.0과 맞아야 앱이 그대로 불러요.
2. 폰에서 앱 APK를 꺼내요: `adb shell pm path com.sunshower.translatekeyboard`로 나온 APK들(기본 APK와 `split_config.<abi>.apk` 등)을 `adb pull`로 받아요.
3. 폰 ABI에 맞는 split APK(예: `split_config.arm64_v8a.apk`) 안의 `lib/<abi>/libchewing_capi.so`를 새로 만든 파일로 바꿔요.
4. 받은 APK를 모두 같은 자기 키로 다시 서명해요(`zipalign` 뒤 `apksigner sign`).
5. 서명이 달라졌으니 Play에서 받은 앱을 먼저 지우고, `adb install-multiple <모든 APK>`로 설치해요.

## English

### Contents
- `libchewing/`: unmodified source of libchewing **v0.12.0** (commit `05ae6bcb9309c466a1b32d69c146bc583be04747`). `libchewing/data/` is the libchewing-data submodule at **v2026.3.22** (commit `c44e81aef24b06f1509f19e1be54c99812d0c43f`).
- `build-android.sh`: builds `libchewing_capi.so` and the dictionary files (`*.dat`) the same way the app does.
- `LICENSE`: full text of the GNU LGPL 2.1 (same as libchewing's `COPYING`).

### Where it is used
- App: TikiTiki, Google Play package `com.sunshower.translatekeyboard`
- Versions: 1.0.0 (versionCode 66) and later
- Purpose: Traditional Chinese conversion for Taiwanese Zhuyin input
- How it is included: unmodified libchewing as a separate shared library, `lib/<abi>/libchewing_capi.so`. The app calls it only through libchewing's C API (`libchewing/capi/include/chewing.h`). The dictionaries (`tsi.dat`, `word.dat`, ...) are downloaded as the Play asset pack `chewing_dict`.

### Toolchain
| Tool | Version |
|---|---|
| Rust | 1.100.0 (libchewing needs 1.88.0 or later) |
| cargo-ndk | 4.1.2 |
| Android NDK | 30.0.16248370 |
| Android API level | 26 (the app's minSdk) |
| ABIs | arm64-v8a, armeabi-v7a, x86_64 |

### Build it yourself
```sh
rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android
cargo install cargo-ndk
export ANDROID_NDK_HOME=/path/to/android-ndk   # e.g. $ANDROID_HOME/ndk/30.0.16248370
./build-android.sh
```
Output goes to `out/jniLibs/<abi>/libchewing_capi.so` and `out/dict/*.dat`. The app strips debug symbols with the NDK's `llvm-strip` when packaging.

### Replace the library with your own build
1. Modify libchewing as you like and build it as above. Keep the C API compatible with v0.12.0 so the app can load it.
2. Pull the app's APKs from your phone: `adb shell pm path com.sunshower.translatekeyboard` lists them (base APK, `split_config.<abi>.apk`, ...); fetch each with `adb pull`.
3. In the split APK for your phone's ABI (e.g. `split_config.arm64_v8a.apk`), replace `lib/<abi>/libchewing_capi.so` with your build.
4. Re-sign all the pulled APKs with the same key of your own (`zipalign`, then `apksigner sign`).
5. The signature changed, so uninstall the Play version first, then install with `adb install-multiple <all APKs>`.

## License
libchewing and libchewing-data are licensed under the GNU Lesser General Public License, version 2.1 or later, except for a few files under other licenses listed in the License section of `libchewing/README.md`. See `LICENSE` and the files in `libchewing/`. The build script in this repository is released under the LGPL 2.1 or later as well.

libchewing과 libchewing-data는 GNU LGPL 2.1 이상을 따라요(몇몇 파일은 다른 라이선스이고, `libchewing/README.md`의 License 절에 적혀 있어요). 이 저장소의 빌드 스크립트도 LGPL 2.1 이상으로 공개해요.
