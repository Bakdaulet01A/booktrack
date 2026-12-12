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

## Not done yet

- Keystore creation and the signed release build (needs the developer's passwords).
- Release notes, tag `v1.0.0`, GitHub Release and push — not started.
