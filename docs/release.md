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

## v1.0.0 build (2026-12-12)

`flutter build apk --release --split-per-abi --obfuscate --split-debug-info=symbols/1.0.0+2 --dart-define-from-file=env/prod.json`, then `bash tool/archive_release.sh 1.0.0+2`.

| APK | versionCode | SHA-256 of the file |
|---|---|---|
| `booktrack-v1.0.0-armeabi-v7a-release.apk` | 1002 | `46c279ad61a4543bc6eb11e1d307770456d38abffa1f6bbf582842e95cf5d0f6` |
| `booktrack-v1.0.0-arm64-v8a-release.apk` | 2002 | `21b01ffe647448540c60fab7d844ccfd52b560c74f7a120cfe1a1bda8aa3a89d` |
| `booktrack-v1.0.0-x86_64-release.apk` | 4002 | `1cc27e98200f40de6177e60f4275f0d8f87b3858a92fddcb3b52e577b8a16548` |

Symbol hashes: `release_archive/v1.0.0/SHA256SUMS`.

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
- [x] 6. `flutter test`: 117 passed, offline, under 15 s (runner 00:07–00:08, 11.3–12.6 s wall, no Gradle running).
- [x] 7. Own icon, adaptive icon, splash (Android 12 included), display name BookTrack — built into the APK.
- [x] 8. Release built with `env/prod.json`, `--obfuscate`, `--split-debug-info`, `--split-per-abi`.
- [x] 9. Signed with BookTrack's own keystore; `apksigner` verifies; certificate matches the keystore; not debug-signed.
- [x] 10. applicationId, versionName, versionCode checked with `aapt2`.
- [x] 11. APKs and debug symbols archived read-only with `SHA256SUMS`.
- [x] 12. No secrets in git: `key.properties` and `*.jks` ignored, history scanned.
- [ ] 13. Installed on a real Android phone over mobile data; About screenshot `docs/screenshot_about_release.png` (F17) — not done.
- [ ] 14. Tag `v1.0.0`, push, GitHub Release with the arm64 APK and the changelog — not done.

## Not done yet

- Checklist boxes 13 and 14.
