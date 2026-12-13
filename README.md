# BookTrack

A university student finds a book in the Open Library catalogue, adds it to a personal library and tracks how many pages are read until it is finished.

Final Project, Mobile Development. Version **1.0.0+2** — [GitHub Release v1.0.0 — Milestone](https://github.com/Bakdaulet01A/booktrack/releases/tag/v1.0.0) (use `booktrack-v1.0.0-arm64-v8a-release.apk` on most phones). Open Library (catalogue), MockAPI `entries` (library), DummyJSON (auth); `USE_FAKES=true` runs everything on deterministic fakes. 150 tests. Changes: `CHANGELOG.md`.

## Run

```
flutter pub get
flutter run --dart-define-from-file=env/dev.json    # fakes, no network
flutter run --dart-define-from-file=env/prod.json   # real APIs
flutter build apk --debug --dart-define-from-file=env/prod.json
```

Demo account (public DummyJSON user): `emilys` / `emilyspass`. In Explore, the queries `offline` and `error` fail on purpose to show the error states.

## Check

```
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
bash tool/check_layers.sh
python -I tool/rule_mutations.py   # each named rule must turn a test red (about 5 min)
```

Fast exam suite (25 of the 150 tests, every feature, the auth gate and all 17 named rules; about 6 s offline), in Windows PowerShell:

```powershell
flutter test --no-pub --tags exam test/exam_suite.dart
```

Timings of both suites: [docs/test-suites.md](docs/test-suites.md).

## Architecture

- `lib/core/` — API client, sealed `ApiException`, JSON reads, secure store, theme, shared state widgets (reused from Lab 2).
- `lib/features/<auth|catalogue|library|profile>/` — model, repository interface, `Fake…` and `Http…` repository, ChangeNotifier, screens.
- `core/storage/file_cache.dart` + `CachingBookRepository` — offline catalogue with the save time.
- `lib/main.dart` — the only place that picks implementations; MultiProvider.
- `test/` mirrors `lib/`.

Docs: [Proposal](PROPOSAL.md) · [Team](TEAM.md) · [Requirements](docs/requirements.md) · [Plan](docs/plan.md) · [API tests](docs/api-tests.md) · [Packages](docs/packages.md) · [Test suites](docs/test-suites.md)

## Release

Signed with BookTrack's own keystore (outside git, `android/key.properties` ignored). Steps, verification and the 14-box checklist: `docs/release.md`.

```
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=symbols/1.0.0+2 --dart-define-from-file=env/prod.json
bash tool/archive_release.sh 1.0.0+2
bash tool/verify_apk.sh --installed emulator-5554   # what is really installed
```

Use `app-arm64-v8a-release.apk` for most phones.

