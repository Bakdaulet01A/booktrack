# Packages

| Package | Why |
|---|---|
| `provider` | ChangeNotifier + MultiProvider, `select` for narrow rebuilds (course standard) |
| `http` | the only HTTP client, used in `core/api/api_client.dart` (no backend SDKs, F8) |
| `flutter_secure_storage` | the auth token (R29) |
| `shared_preferences` | small settings: appearance, later the default shelf and last query (R20) |
| `path_provider` | documents directory for the catalogue file cache and the profile photo (R30, R32) |
| `package_info_plus` | version on the About screen (F17) |

Planned with the profile feature: `image_picker`, `permission_handler` (R31). Dev: `flutter_test`, `flutter_lints`.

`pubspec.lock` is committed.
