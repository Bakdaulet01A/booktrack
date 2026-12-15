# Changelog

All notable changes to BookTrack. Versions follow `pubspec.yaml` (`name+build`).

## [Unreleased] — towards 1.1.0

### Added
- "Open in Open Library" on Book Details, with a message and the link when no browser opens (R27).
- After saving Reading Progress, My Library and Book Details confirm what was saved ("Saved: … — N of M pages") from the returned entry (R25).

### Docs
- `docs/trace.md` (a real trace of a planted crash, R38), `docs/decisions.md` (15 decisions, F14), README for a stranger with screenshots (R45, F18), manual checks of R25, R27, R29 and F9 on the emulator.

### Quality
- Tests that answers arriving after a screen is closed are dropped (R12).
- `tool/rule_mutations.py`: every named rule is broken once and must turn a test red; 17 of 17 do (`docs/rule-tests.md`, R36). Added tests for the 1–5 star range and the `TypeError` path of JSON parsing; the stale-search test now really orders the answers.
- 150 offline tests.
- Fast exam suite: `flutter test --no-pub --tags exam test/exam_suite.dart` runs 25 of them (every feature, the auth gate, all 17 named rules) in one isolate, about 6 s, and fails on any network use (F12, `docs/test-suites.md`). `tool/rule_mutations.py --exam` checks the rules against it.

## [1.0.0+2] — 2026-12-12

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
