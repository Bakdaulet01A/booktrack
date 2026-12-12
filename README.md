# BookTrack

A university student finds a book in the Open Library catalogue, adds it to a personal library and tracks how many pages are read until it is finished.

Final Project, Mobile Development. Stage: **all eight screens on fakes** — Login, Explore, Book Details, My Library, Reading Progress, Statistics, Profile, About run on deterministic fake repositories; real APIs are not wired yet. 88 tests.

## Run

```
flutter pub get
flutter run --dart-define=USE_FAKES=true
```

Demo account (public DummyJSON user): `emilys` / `emilyspass`. In Explore, the queries `offline` and `error` fail on purpose to show the error states.

## Check

```
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
bash tool/check_layers.sh
```

## Architecture

- `lib/core/` — API client, sealed `ApiException`, JSON reads, secure store, theme, shared state widgets (reused from Lab 2).
- `lib/features/<auth|catalogue|library|profile>/` — model, repository interface, `Fake…` and later `Http…` repository, ChangeNotifier, screens.
- `lib/main.dart` — the only place that picks implementations; MultiProvider.
- `test/` mirrors `lib/`.

Docs: [Proposal](PROPOSAL.md) · [Team](TEAM.md) · [Requirements](docs/requirements.md) · [Plan](docs/plan.md) · [API tests](docs/api-tests.md) · [Packages](docs/packages.md)
