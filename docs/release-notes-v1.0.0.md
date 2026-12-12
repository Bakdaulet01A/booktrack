# BookTrack v1.0.0 — Milestone

First release of BookTrack, the Final Project for the Mobile Development course: find a book in the Open Library catalogue, keep it in a personal library and track how many pages you have read.

## What's in it

- **Explore**: search Open Library as you type, with server paging and book details.
- **My Library**: add books, update reading progress, rate, delete with confirmation; shelves Want / Reading / Finished (stored on MockAPI).
- **Statistics**: books and pages read, from the library joined with the catalogue.
- **Sign in** with the public DummyJSON demo account (`emilys` / `emilyspass`); the token is kept in secure storage and sent only to DummyJSON. An expired session returns to the login screen.
- **Offline**: the catalogue falls back to saved results with the time they were saved; the library keeps the last loaded list; Retry everywhere.
- **Profile**: photo from camera or gallery with every permission state; dark mode and default shelf are kept.
- **About**: version, mode (real APIs / fake data), build mode and environment.

## Downloads

| File | For | SHA-256 |
|---|---|---|
| `booktrack-v1.0.0-arm64-v8a-release.apk` | most Android phones (64-bit ARM) | `eb2bc99c5ca9533ad761f6ee56735b7e2a32c444b1a30e2e16087fa80c2e4266` |
| `booktrack-v1.0.0-armeabi-v7a-release.apk` | older 32-bit ARM phones | `5dc96f9b10cc848a4a767476e90876a9d2d39f8b96ae1845c477b19dfaf46573` |
| `booktrack-v1.0.0-x86_64-release.apk` | x86_64 emulators | `317a317cd9eb3dd9174d5eeb5b921b8db995053cba24c16e2ec2d713e6fa59fa` |

`SHA256SUMS` (from the release archive) also lists the hashes of the debug symbol files; the symbols themselves are kept privately and are not published. Android 7.0 (API 24) or newer. Version 1.0.0, build 2 (version codes 1002 / 2002 / 4002 per ABI).

## Verified

- Signed with BookTrack's own release key (certificate SHA-256 `a93941cf5f06d02edcc1f845f2e8e9d85015c8bf0ef22399d8c37092960b55be`); `apksigner` verifies all three APKs.
- Built with `--obfuscate --split-debug-info` and `env/prod.json`; not debuggable; INTERNET and CAMERA permissions.
- 127 offline tests pass; `flutter analyze` reports no issues.
- The x86_64 APK was installed on a Pixel 7 emulator (Android 14): sign-in works, About shows 1.0.0 (4002), real APIs, release, prod.

## Known limitations

- Not yet tested on a physical Android phone.
- MockAPI and DummyJSON are public demo services: the library is shared demo data, not a private account.
- iOS was not built (developed on Windows).

Full history: [CHANGELOG.md](https://github.com/Bakdaulet01A/booktrack/blob/v1.0.0/CHANGELOG.md).
