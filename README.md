# BookTrack

A university student finds a book in the Open Library catalogue, adds it to a personal library and tracks how many pages are read until it is finished.

Final Project, Mobile Development. Latest version **1.1.0+3** — [GitHub Release v1.1.0 — Final Release](https://github.com/Bakdaulet01A/booktrack/releases/tag/v1.1.0); earlier: [v1.0.0 — Milestone](https://github.com/Bakdaulet01A/booktrack/releases/tag/v1.0.0). Changes: [CHANGELOG.md](CHANGELOG.md).

## Demo video

[docs/booktrack_demo.webm](docs/booktrack_demo.webm) — screen recording on the Android emulator, 1 min 9 s, WebM (VP9 1080×2400, Vorbis audio), 48 MB. Plays in a web browser (checked in a Chromium-based one); on GitHub use "View raw" to download it.

## Screenshots

Android emulator, real APIs.

| Explore offline | My Library after saving | My Library offline | About (release) |
|---|---|---|---|
| <img src="docs/postman/16_real_offline_cache.png" width="180" alt="Explore in airplane mode showing saved results with the save time and Retry"> | <img src="docs/postman/19_r25_saved_progress.png" width="180" alt="My Library with the message Saved: The Hobbit, 150 of 310 pages"> | <img src="docs/postman/21_f9_library_offline.png" width="180" alt="My Library in airplane mode keeping the last list with a no-connection banner and Retry"> | <img src="docs/postman/18_release_v1.0.0_about.png" width="180" alt="About screen of the release build: version, mode, environment and hosts"> |

## What it does

- **Sign in** with a DummyJSON account; the token is kept in secure storage, the app opens signed in after a restart, and any 401 sends you back to login.
- **Explore**: search Open Library as you type, page through results, open Book Details, open the book on openlibrary.org. Without a network the last results are shown with the time they were saved.
- **My Library**: add a book, filter by shelf (Want to read, Reading, Finished), edit progress, pages, rating and notes, delete with confirmation. Without a network the last loaded list stays with Retry.
- **Statistics**: books and pages read, joined with catalogue data.
- **Profile**: photo from the camera or gallery (with the permission flow), dark mode, default shelf, About with version, mode, environment and hosts.

## Install the APK

From the [v1.1.0 release](https://github.com/Bakdaulet01A/booktrack/releases/tag/v1.1.0) download `booktrack-v1.1.0-arm64-v8a-release.apk` (most phones), check it against `SHA256SUMS`, and install it with Android's "install unknown apps" allowed. Demo account (public DummyJSON user): `emilys` / `emilyspass`.

## Run from source

Needs Flutter (built with 3.47.4, stable) and an Android emulator or device.

```
flutter pub get
flutter run --dart-define-from-file=env/dev.json    # deterministic fakes, no network
flutter run --dart-define-from-file=env/prod.json   # real APIs
```

In fake mode the Explore queries `offline` and `error` fail on purpose to show the error states.

| Service | Used for |
|---|---|
| [Open Library](https://openlibrary.org) | catalogue search and book details |
| [MockAPI](https://mockapi.io) resource `entries` | library CRUD |
| [DummyJSON](https://dummyjson.com) | sign in, `/auth/me` |

## Tests and checks

```
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test                         # 152 tests, offline
bash tool/check_layers.sh            # prints nothing when the layers are respected
python -I tool/rule_mutations.py     # each of 17 named rules must turn a test red (about 5 min)
```

Fast exam suite (25 of the 152 tests: every feature, the auth gate and all 17 named rules; about 6 s, no network), in Windows PowerShell:

```powershell
flutter test --no-pub --tags exam test/exam_suite.dart
```

Timings of both suites: [docs/test-suites.md](docs/test-suites.md). Rule checks: [docs/rule-tests.md](docs/rule-tests.md), [docs/rule-tests-exam.md](docs/rule-tests-exam.md).

## Architecture

- `lib/core/` — one `ApiClient` (one instance per host), sealed `ApiException`, safe JSON reads, secure store, file cache, theme, shared state widgets.
- `lib/features/<auth|catalogue|library|profile>/` — model, repository interface with `Http…` and `Fake…` implementations, ChangeNotifier, screens.
- `lib/main.dart` — the only place that picks fakes or real repositories (`USE_FAKES`) and wires them with `MultiProvider`.
- `test/` mirrors `lib/`.

Why it is built this way, with the alternatives not taken: [docs/decisions.md](docs/decisions.md).

## Team

Bakdaulet Absatarov ([Bakdaulet01A](https://github.com/Bakdaulet01A)) — all code, tests and docs so far. The course pairs students; a partner has not been assigned, so owners and reviewers in [TEAM.md](TEAM.md) are still open.

## Release

Signed with BookTrack's own keystore (outside git, `android/key.properties` ignored). Steps, verification and the 14-box checklist: [docs/release.md](docs/release.md).

```
flutter clean
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=symbols/1.1.0+3 --dart-define-from-file=env/prod.json
bash tool/archive_release.sh 1.1.0+3
bash tool/verify_apk.sh --installed emulator-5554   # what is really installed
```

## Not done yet

- Install on a physical Android phone over mobile data (only the emulator so far).
- The demo video is 1 min 9 s, not 2 minutes (see F18 in `docs/requirements.md`).
- iOS is not built (developed on Windows).

## Docs

[Proposal](PROPOSAL.md) · [Team](TEAM.md) · [Requirements](docs/requirements.md) · [Decisions](docs/decisions.md) · [Plan](docs/plan.md) · [API tests](docs/api-tests.md) · [Manual checks](docs/manual-checks.md) · [Trace](docs/trace.md) · [Packages](docs/packages.md) · [Test suites](docs/test-suites.md) · [Release](docs/release.md)
