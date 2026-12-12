# Release v1.0.0 — preparation

Version `1.0.0+2` (`pubspec.yaml`), applicationId `com.bakdaulet.booktrack`, display name **BookTrack** (Android `android:label`, iOS `CFBundleDisplayName`).

## Icon and splash

- Source: `tool/make_icons.py` draws an original icon (cream open book with an amber bookmark on the app's brown `#8A4B2A`) into `assets/icon/` — `icon.png` (legacy and iOS), `foreground.png` (adaptive foreground, inside the safe circle), `splash.png` (Android 12 splash icon, inside the 768 px circle of 1152 px).
- `dart run flutter_launcher_icons` — legacy mipmaps, adaptive icon (`mipmap-anydpi-v26`, background `#8A4B2A`, monochrome layer), iOS icons. After running it, revert its change to `ios/Runner.xcodeproj/project.pbxproj` (it rewrites `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS`).
- `dart run flutter_native_splash:create` — splash before Android 12 (`launch_background.xml`), Android 12+ (`values-v31`, `values-night-v31`: `windowSplashScreenBackground`, `windowSplashScreenAnimatedIcon`), iOS launch screen.
- Both tools are dev dependencies only; Android SDK, AGP, Gradle and `permission_handler` were not changed.

## Signing

The release is signed with BookTrack's own upload keystore, created only for this app (not the Lab 2 key). The keystore and its passwords stay outside git:

- keystore: outside the repository, for example `C:/Users/<you>/keys/booktrack-upload.jks`;
- `android/key.properties` (ignored by `.gitignore` and `android/.gitignore`), format in `android/key.properties.example`;
- `android/app/build.gradle.kts` uses the `release` signing config when `key.properties` exists; without it the release build is debug-signed, logs a warning and must not be published.

Steps (done by the developer, not by tools):

1. `keytool -genkeypair -v -keystore C:/Users/<you>/keys/booktrack-upload.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias booktrack` — enter the passwords and the name fields when asked.
2. Copy `android/key.properties.example` to `android/key.properties` and fill in the path and passwords.
3. `flutter build apk --release --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=symbols/1.0.0`
4. `keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk` — the certificate must show the BookTrack owner, not "Android Debug".
5. Keep a backup of the keystore and the passwords outside the repository; losing them means the app cannot be updated with the same signature.

## Secrets check (2026-12-12)

- `git log --all --name-only`: no `key.properties`, `*.jks`, `*.keystore`, `*.p12`, `*.pem`, `.env` or `local.properties` was ever committed.
- `git grep` over all commits: no JWT (`eyJ…`), no filled `storePassword`, no private key block.
- Postman screenshots: tokens in #11 are masked; #13–#16 show no tokens.

## Failed first build: no INTERNET permission (2026-12-12)

The first signed v1.0.0 build (21:37) installed on the Pixel 7 emulator (Android 14, x86_64), but sign-in showed "No connection. Check the network and retry." — reported by the developer; `dumpsys package` showed no `android.permission.INTERNET`. Cause: Flutter's template declares INTERNET only in the `debug` and `profile` manifests, and release builds use only `src/main/AndroidManifest.xml`. `aapt2` confirmed that the old APKs list only CAMERA.

- Fix: INTERNET added to `android/app/src/main/AndroidManifest.xml`; `test/platform/android_manifest_test.dart` fails if INTERNET or CAMERA disappears from it.
- The failed build is kept, read-only, in `release_archive/failed/v1.0.0-no-internet/` (with `FAILED.md`) and `release_archive/failed/booktrack-v1.0.0-no-internet.zip`; its original symbols folder is `symbols/1.0.0+2-failed-no-internet/`. Not to be published.
- The version stays `1.0.0+2`, because the failed build was never published.
- Lesson: after a change outside Dart code, run `flutter clean` before the release build. A cached build did not write `--split-debug-info` files; `tool/archive_release.sh` stopped on "missing symbols", and the clean rebuild produced them.

## v1.0.0 build (2026-12-12, fixed, 21:57)

`flutter build apk --release --split-per-abi --obfuscate --split-debug-info=symbols/1.0.0+2 --dart-define-from-file=env/prod.json`, then `bash tool/archive_release.sh 1.0.0+2`.

| APK | versionCode | SHA-256 of the file |
|---|---|---|
| `booktrack-v1.0.0-armeabi-v7a-release.apk` | 1002 | `30618dfea822473057fedd701a0c7e00aa4b7900c5397f936258bd82083bd5a6` |
| `booktrack-v1.0.0-arm64-v8a-release.apk` | 2002 | `aa2362032751d9ca4691f21bff135c6a093915e164408120bc46188d442f2266` |
| `booktrack-v1.0.0-x86_64-release.apk` | 4002 | `68933ed7797d1543b6032b54466b99c110158186f53665ce8a73fc013b841e8f` |

Symbol hashes: `release_archive/v1.0.0/SHA256SUMS`.

- Permissions in every APK (`aapt2 dump badging`): `android.permission.INTERNET`, `android.permission.CAMERA`, and AndroidX's own `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. Gallery picking uses the system photo picker and needs no storage permission.
- The debug symbols are byte-identical to the failed build's: the Dart code did not change, only the manifest.
- `--split-per-abi` adds 1000 × ABI number to the build number 2 (Flutter's rule), hence 1002 / 2002 / 4002. versionName `1.0.0`, applicationId `com.bakdaulet.booktrack`, label `BookTrack` (`aapt2 dump badging`).
- `apksigner verify --print-certs`: all three APKs verify (v2 scheme); signer certificate SHA-256 `a93941cf5f06d02edcc1f845f2e8e9d85015c8bf0ef22399d8c37092960b55be`, the same as `keytool -list` of `booktrack-upload.jks` alias `booktrack`; DN `CN=Absatarov Bakdaulet, L=Almaty, ST=Kazakhstan, C=KZ` — not the Android debug certificate.
- Archive (ignored by git): `release_archive/v1.0.0/` (`apk/`, `symbols/` for arm, arm64, x64, `SHA256SUMS`) and `release_archive/booktrack-v1.0.0.zip`, read-only. `tool/archive_release.sh` refuses to run when the version folder exists, so later builds cannot overwrite it. Keep a copy of the archive outside this folder as well.
- Note: `apksigner` needs `JAVA_HOME`, for example `C:/Program Files/Android/Android Studio/jbr`.

## Release checklist v1.0.0 (14 boxes)

- [x] 1. Version `1.0.0+2` in `pubspec.yaml`.
- [x] 2. `CHANGELOG.md` entry for 1.0.0.
- [x] 3. `flutter analyze`: No issues found.
- [x] 4. `dart format .`: 0 changed.
- [x] 5. `bash tool/check_layers.sh`: empty.
- [x] 6. `flutter test`: 119 passed, offline, under 15 s with a warm build (runner 00:07, 12.1 s wall, no Gradle running; the first run after `flutter clean` took 00:11 / 22.3 s).
- [x] 7. Own icon, adaptive icon, splash (Android 12 included), display name BookTrack — built into the APK.
- [x] 8. Release built with `env/prod.json`, `--obfuscate`, `--split-debug-info`, `--split-per-abi`.
- [x] 9. Signed with BookTrack's own keystore; `apksigner` verifies; certificate matches the keystore; not debug-signed.
- [x] 10. applicationId, versionName, versionCode and permissions (INTERNET, CAMERA) checked with `aapt2`.
- [x] 11. APKs and debug symbols archived read-only with `SHA256SUMS`.
- [x] 12. No secrets in git: `key.properties` and `*.jks` ignored, history scanned.
- [ ] 13. Installed on a real Android phone over mobile data; About screenshot `docs/screenshot_about_release.png` (F17) — not done.
- [ ] 14. Tag `v1.0.0`, push, GitHub Release with the arm64 APK and the changelog — not done.

## Not done yet

- Checklist boxes 13 and 14.
