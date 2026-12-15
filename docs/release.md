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

- Fix: INTERNET added to `android/app/src/main/AndroidManifest.xml`; a test (now in `test/core/env_test.dart`, group "android manifest") fails if INTERNET or CAMERA disappears from it.
- The failed build is kept, read-only, in `release_archive/failed/v1.0.0-no-internet/` (with `FAILED.md`) and `release_archive/failed/booktrack-v1.0.0-no-internet.zip`; its original symbols folder is `symbols/1.0.0+2-failed-no-internet/`. Not to be published.
- The version stays `1.0.0+2`, because the failed build was never published.
- Lesson: after a change outside Dart code, run `flutter clean` before the release build. A cached build did not write `--split-debug-info` files; `tool/archive_release.sh` stopped on "missing symbols", and the clean rebuild produced them.

## About showed "debug" and "local" (2026-12-12)

Reported by the developer after installing the fixed build: About showed Build `debug` and Environment `local` (version 1.0.0 (2), real APIs, correct hosts).

Findings:

1. **The installed app was not the release APK.** `dumpsys package`: versionCode 2 (the x86_64 release is 4002), flag `DEBUGGABLE`. The APK pulled from the emulator (76 MB, all three ABIs, signer `CN=Android Debug`, SHA-256 `1f6c9d94…b2dc41f`) is byte-identical to `build/app/outputs/flutter-apk/app-debug.apk` built at 22:03:24 and installed at 22:03:30 — a `flutter run` without `--dart-define-from-file`, which replaced the release install.
2. **About is correct.** Build = `Env.buildMode`, from `kReleaseMode` / `kProfileMode`. Environment = `String.fromEnvironment('ENV', defaultValue: 'local')`; without an env file every define is its default, so `local` and real APIs.
3. **The release really gets `env/prod.json`.** `libapp.so` of the archived x86_64 release contains `prod` and `release`, and neither `local` nor `debug`.
4. **Build mode does use `kReleaseMode`**, tested in `test/core/env_test.dart`.

Changes, so a missing env file cannot be mistaken for a configured build:

- `Env.hasEnvFile` (`bool.hasEnvironment('ENV')`); About shows `Env.environment`, which is `local (no env file)` when no env file was given. Values still come only from the build.
- `test/core/env_test.dart`: build-mode labels and their link to `kReleaseMode`, environment label with and without a file, `env/prod.json` (ENV prod, real APIs, the same hosts as `Env`), `env/dev.json`, every key in the env files is read by `Env`.
- `tool/verify_apk.sh <apk>` or `--installed [serial]`: fails on a debuggable APK, a signer other than the BookTrack certificate, missing INTERNET, or ENV other than `prod` in `libapp.so`. On the emulator's installed app it reported `debuggable`, signer `CN=Android Debug` and `no AOT libapp.so`; all three new release APKs pass.
- Rebuilt (About code changed). The previous working build is kept read-only in `release_archive/superseded/v1.0.0-before-env-label/` (with `SUPERSEDED.md`) and its symbols in `symbols/1.0.0+2-superseded-env-label/`.

To install the release over a debug install, uninstall first (different signer; this deletes the app's data on that device), then `adb install` the archived APK and run `bash tool/verify_apk.sh --installed emulator-5554`.

## v1.0.0 build (2026-12-12, current, 22:12)

`flutter build apk --release --split-per-abi --obfuscate --split-debug-info=symbols/1.0.0+2 --dart-define-from-file=env/prod.json`, then `bash tool/archive_release.sh 1.0.0+2`.

| APK | versionCode | SHA-256 of the file |
|---|---|---|
| `booktrack-v1.0.0-armeabi-v7a-release.apk` | 1002 | `5dc96f9b10cc848a4a767476e90876a9d2d39f8b96ae1845c477b19dfaf46573` |
| `booktrack-v1.0.0-arm64-v8a-release.apk` | 2002 | `eb2bc99c5ca9533ad761f6ee56735b7e2a32c444b1a30e2e16087fa80c2e4266` |
| `booktrack-v1.0.0-x86_64-release.apk` | 4002 | `317a317cd9eb3dd9174d5eeb5b921b8db995053cba24c16e2ec2d713e6fa59fa` |

Symbol hashes: `release_archive/v1.0.0/SHA256SUMS`.

- Permissions in every APK (`aapt2 dump badging`): `android.permission.INTERNET`, `android.permission.CAMERA`, and AndroidX's own `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. Gallery picking uses the system photo picker and needs no storage permission.
- New debug symbols (the Dart code changed with the About fix); all three APKs pass `tool/verify_apk.sh`.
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
- [x] 6. `flutter test`: 127 passed, offline, under 15 s with a warm build (runner 00:09, 13.9 s wall; the first run after `flutter clean` took 00:13 / 23.8 s).
- [x] 7. Own icon, adaptive icon, splash (Android 12 included), display name BookTrack — built into the APK.
- [x] 8. Release built with `env/prod.json`, `--obfuscate`, `--split-debug-info`, `--split-per-abi`.
- [x] 9. Signed with BookTrack's own keystore; `apksigner` verifies; certificate matches the keystore; not debug-signed; `tool/verify_apk.sh` passes (not debuggable, ENV=prod).
- [x] 10. applicationId, versionName, versionCode and permissions (INTERNET, CAMERA) checked with `aapt2`.
- [x] 11. APKs and debug symbols archived read-only with `SHA256SUMS`.
- [x] 12. No secrets in git: `key.properties` and `*.jks` ignored, history scanned.
- [ ] 13. Installed on a real Android phone over mobile data; About screenshot `docs/screenshot_about_release.png` (F17) — not done.
- [x] 14. Tag `v1.0.0`, push, GitHub Release with the three APKs, `SHA256SUMS` and release notes — published 2026-12-12.

## Emulator check of the release (2026-12-12)

The archived x86_64 APK of the 22:12 build, installed on the Pixel 7 emulator (Android 14), passed `tool/verify_apk.sh --installed` and showed About 1.0.0 (4002), real APIs, release, prod (screenshot 18) — reported by the developer, see `docs/manual-checks.md`.

## Published (2026-12-12)

https://github.com/Bakdaulet01A/booktrack/releases/tag/v1.0.0 — "BookTrack v1.0.0 — Milestone", not a draft or pre-release, tag `v1.0.0` → `a924698`. Assets: the three APKs and `SHA256SUMS` from `release_archive/v1.0.0` (plus GitHub's source archives). Debug symbols, keystore and `key.properties` are not published.

Checked 2026-12-13: the page answers 200; every asset downloads; the downloaded `SHA256SUMS` is identical to the archive's; each downloaded APK matches its hash and passes `tool/verify_apk.sh` (not debuggable, INTERNET, BookTrack key, ENV=prod).

## Not done yet

- Checklist box 13 (physical phone).

## Release v1.1.0 (built 2026-12-15)

Command, after `flutter clean` (see the lesson above):

```
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=symbols/1.1.0+3 --dart-define-from-file=env/prod.json
bash tool/archive_release.sh 1.1.0+3
```

- Same keystore and applicationId as v1.0.0; versionName 1.1.0, versionCode 1003 / 2003 / 4003; minSdk 24, targetSdk and compileSdk 36; label BookTrack (`aapt2`).
- `tool/verify_apk.sh` on all three APKs: not debuggable, INTERNET, CAMERA (check added to the script in this release), signed with the BookTrack key, ENV=prod compiled in. `apksigner verify`: verifies, v2 scheme, one signer.
- The build warned that the ELF contains DWARF debugging information. Checked: `libapp.so` inside the APK has no `.debug_*` sections; they are only in the split symbol files, as intended.
- Archive (ignored by git, read-only): `release_archive/v1.1.0/` (`apk/`, `symbols/`, `SHA256SUMS`) and `release_archive/booktrack-v1.1.0.zip`. `SHA256SUMS` re-checked. After archiving, `release_archive/v1.0.0/SHA256SUMS` still verifies and `booktrack-v1.0.0.zip` has the same hash, so v1.0.0 is unchanged; tag `v1.0.0` still points to `a924698`.
- Release notes: `docs/release-notes-v1.1.0.md`.

## Release checklist v1.1.0 (14 boxes)

- [x] 1. Version `1.1.0+3` in `pubspec.yaml`.
- [x] 2. `CHANGELOG.md` entry for 1.1.0 (changes since v1.0.0).
- [x] 3. `flutter analyze`: No issues found.
- [x] 4. `dart format .`: 0 changed (106 files).
- [x] 5. `bash tool/check_layers.sh`: empty.
- [x] 6. `flutter test`: 152 passed offline (runner 00:26 in this run, not under 15 s); exam suite `00:05 +25` (F12 is met by the exam suite only; see `docs/test-suites.md`).
- [x] 7. Own icon, adaptive icon, splash, display name BookTrack — unchanged since v1.0.0, built into the APK.
- [x] 8. Release built with `env/prod.json`, `--obfuscate`, `--split-debug-info`, `--split-per-abi`.
- [x] 9. Signed with BookTrack's own keystore; `apksigner` verifies; certificate matches; `tool/verify_apk.sh` passes.
- [x] 10. applicationId, versionName, versionCode and permissions (INTERNET, CAMERA) checked with `aapt2`.
- [x] 11. APKs and debug symbols archived read-only with `SHA256SUMS`.
- [x] 12. No secrets in git: `key.properties` and `*.jks` ignored (re-checked below).
- [ ] 13. Installed on a real Android phone over mobile data — not done.
- [x] 14. Tag `v1.1.0` pushed, GitHub Release v1.1.0 published with the three APKs and `SHA256SUMS` — 2026-12-15 (see below).

## Emulator check of v1.1.0 (2026-12-15)

The archived x86_64 APK, installed on the Android emulator, passed `tool/verify_apk.sh --installed` (all five checks) and showed About 1.1.0 (4003), real APIs, release, prod (screenshot 23); sign-in works; My Library offline keeps the book and progress with a readable Retry (screenshot 24) — reported by the developer, see `docs/manual-checks.md`.

## Files to attach to the GitHub Release v1.1.0

From `release_archive/v1.1.0/`: `apk/booktrack-v1.1.0-arm64-v8a-release.apk`, `apk/booktrack-v1.1.0-armeabi-v7a-release.apk`, `apk/booktrack-v1.1.0-x86_64-release.apk`, `SHA256SUMS`. Release text: `docs/release-notes-v1.1.0.md`. Not to attach: `symbols/`, the keystore, `key.properties`.

## Published v1.1.0 (2026-12-15)

https://github.com/Bakdaulet01A/booktrack/releases/tag/v1.1.0 — "BookTrack v1.1.0 — Final Release", published by the developer, not a draft or pre-release, tag `v1.1.0` → `c8b9d4c`. Assets: the three APKs and `SHA256SUMS` from `release_archive/v1.1.0` (plus GitHub's two source archives). Debug symbols, keystore and `key.properties` are not published.

Checked 2026-12-15: the page answers 200; every asset downloads; the downloaded `SHA256SUMS` and the three APKs are byte-identical to the archive; `sha256sum -c` passes; `tool/verify_apk.sh` passes on each downloaded APK (not debuggable, INTERNET, CAMERA, BookTrack key, ENV=prod; version codes 1003 / 2003 / 4003, versionName 1.1.0). Release v1.0.0 still lists its four assets and tag `v1.0.0` still points to `a924698`.

Open: checklist box 13 (physical phone) for both releases.
