# Changelog

All notable changes to BookTrack. Versions follow `pubspec.yaml` (`name+build`).

## [1.0.0+2] — 2026-12-12 (not published yet)

First release candidate.

### Added
- Catalogue search on Open Library with search-as-you-type, server paging and book details.
- Personal library on MockAPI `entries`: add, edit progress, rate, delete with confirmation; shelves Want / Reading / Finished.
- Reading progress rules (page ≤ total, finished = all pages, rating needs a started book) and statistics.
- DummyJSON sign-in; token in secure storage, sent only to DummyJSON; any 401 signs out and opens login.
- Offline catalogue from a file cache with the save time; offline banners and Retry.
- Profile photo from camera or gallery with every permission state; dark mode and default shelf kept after restart.
- `USE_FAKES` with `env/dev.json` (fakes) and `env/prod.json` (real APIs); About shows version, mode, environment and hosts.
- Original icon, adaptive icon, splash (Android 12 included); display name BookTrack.
- Release signing with BookTrack's own keystore (outside git); obfuscated split-per-ABI build; symbols archived per version.

### Fixed (before publishing)
- Release builds now declare `android.permission.INTERNET`; the first 1.0.0 build lacked it and could not reach any API.

- About marks a build made without an env file (`local (no env file)`), so a plain `flutter run` cannot be mistaken for the production build.

### Quality
- `tool/verify_apk.sh` checks an APK or the installed app: not debuggable, BookTrack signer, INTERNET, ENV=prod.
- 127 offline tests; `flutter analyze` 0 issues; `dart format` clean; layer script clean.

## [0.1.0+1] — 2026-12-12 (internal)

- Fake-first skeleton and all eight screens on deterministic fake repositories.
