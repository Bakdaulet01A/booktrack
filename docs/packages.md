# Packages

| Package | Why |
|---|---|
| `provider` | ChangeNotifier + MultiProvider, `select` for narrow rebuilds (course standard) |
| `http` | the only HTTP client, used in `core/api/api_client.dart` (no backend SDKs, F8) |
| `flutter_secure_storage` | the auth token (R29) |
| `shared_preferences` | small settings: appearance, later the default shelf and last query (R20) |
| `path_provider` | documents directory for the catalogue file cache (`FileCache`) and the profile photo (R30, R32) |
| `package_info_plus` | version on the About screen (F17) |

| `image_picker` | camera and gallery for the profile photo (R31) |
| `permission_handler` **12.0.3 (pinned)** | the camera permission flow: every `PermissionStatus`, `openAppSettings()` (R31) |
| `url_launcher` 6.3.3 | "Open in Open Library" on Book Details (R27), behind `LinkOpener`; the Android plugin compiles with Flutter's default compile SDK, so no SDK change |

Dev: `flutter_test`, `flutter_lints`.

## Why `permission_handler` is pinned to 12.0.3

`permission_handler` 13.x pulls `permission_handler_android` 14.x, and every 14.x release (14.0.0–14.2.1) builds with `compileSdk = 37`. BookTrack keeps the Flutter default compile SDK 36 with AGP 9.1.0, so the debug build failed in `:app:checkDebugAarMetadata`. Lab 2 (same versions) builds only because its `compileSdk` was raised to 37.

12.0.3 depends on `permission_handler_android` ^13.0.0 → 13.0.1 (`compileSdkVersion 35`), which builds against SDK 36 without touching the SDK, Gradle or AGP. The API the app uses (`Permission.camera.request()`, `PermissionStatus` values, `openAppSettings()`) is the same. Checked on 2026-12-12: `flutter analyze` clean, 88 tests green, `flutter build apk --debug --dart-define=USE_FAKES=true` built `app-debug.apk`. Upgrade again when the project moves to compile SDK 37.

`pubspec.lock` is committed.

Dev only: `url_launcher_platform_interface`, `plugin_platform_interface` — replace the platform in `test/core/links/link_opener_test.dart`.
