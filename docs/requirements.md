# Requirements: R1–R45 (Lab 2) and F1–F18 (Final Project)

Status legend: **Done** — in code and checked (tests, analyzer); **Partial** — some parts done and checked; **Planned** — not built yet. Statuses change only after a check.

Stage: all eight screens on fake repositories (2026-12-12). Manual emulator checks so far: Login and Explore only (`docs/manual-checks.md`); real APIs are not wired.

R1–R45 apply unchanged (Final Project brief, section 3). Their short titles below are taken from the Lab 2 requirement list as recorded in `lab2/docs/requirements.md`; the Lab 2 brief is the authoritative wording.

## R1–R45 (Lab 2, unchanged)

| R | Requirement (short) | How BookTrack meets it | Status |
|---|---|---|---|
| R1 | `TEAM.md`: owners, reviewers, backend, decisions | `TEAM.md` (owners `_TBD_` until the pair is formed) | Planned |
| R2 | Pull requests reviewed by the partner | branch + PR per change | Planned |
| R3 | `git shortlog -sn`, both ≥ 35 %; meaningful commit messages | — | Planned |
| R4 | `CHANGELOG.md` matching the Releases | Keep a Changelog | Planned |
| R5 | One `ApiClient` in `core/api` | `lib/core/api/api_client.dart` from Lab 2, 8 tests in `test/core/api/`; used by the Http repositories in Step 3 | Partial |
| R6 | Sealed `ApiException` family, exhaustive switch to the UI | `api_exception.dart` (6 subclasses); exhaustive switch in `core/widgets/error_view.dart`, used by Explore and Login | Done |
| R7 | Abstract repository + `Http…` + `Fake…` per resource (`failWith`, `delay`) | interfaces + `Fake…Repository` (`failWith`, `delay`) for books, entries, auth; `Http…` in Step 3 | Partial |
| R8 | Real CRUD against the backend (POST 201, PUT, DELETE) | MockAPI `entries` | Planned |
| R9 | Token only where needed; models carry no token | token only in `SecureStore` via `AuthModel`; `AuthUser` has no token field; ApiClient wiring in Step 3 | Partial |
| R10 | `package:http` only in `core/api`; `tool/check_layers.sh` empty | no `package:http` outside `core/api`; `tool/check_layers.sh` prints nothing | Done |
| R11 | Request logging in debug only, no headers | `ApiClient._log` | Planned |
| R12 | No late answers after dispose / stale requests dropped | generation counter in `SearchModel` (test `a late answer to an older query is dropped`); notifiers ignore answers after dispose; manual navigation check pending | Partial |
| R13 | Immutable models, `copyWith`, `fromJson`/`toJson`, nested JSON | `Book` (search / work / cache JSON, `description` string or object), `LibraryEntry`; `copyWith`, round-trip tests | Done |
| R14 | Safe JSON reading: `num` → int/double, nullable, no `!` | `json_read.dart`; `num` → `toInt`, nullable reads, no `!` | Done |
| R15 | `FormatException` → `BadResponseException` with the field | models throw `FormatException` naming the field (tested); wrapping into `BadResponseException` comes with the Http repositories | Partial |
| R16 | Derived values as getters | `LibraryEntry.progress`, `pagesLeft`, `isFinished`; `LibraryModel.readingCount`, `visibleEntries`; `LibraryStats` | Done |
| R17 | One `ChangeNotifier` per feature, repository via constructor | `AuthModel`, `SearchModel`, `LibraryModel`, `SettingsModel`, repository through the constructor | Done |
| R18 | `select` for narrow rebuilds | `select` in `BookTrackApp` (appearance), `HomeShell` (reading badge), `ShelfFilter`, `ReadingProgressScreen` (saving), `SearchField` | Done |
| R19 | Wiring only in `main.dart`; `USE_FAKES` switch | implementations chosen only in `main.dart`; only fakes exist, real switch in Step 3 | Partial |
| R20 | Settings model on prefs, loaded before `runApp` | `SettingsModel(prefs)`, prefs loaded before `runApp`; test `a changed appearance survives a restart` | Done |
| R21 | Four states: loading, error, empty, data (+ offline banner) | `LoadingView`, `ErrorView`, `EmptyView`; Explore, My Library and Statistics have the four states (widget tests) | Done |
| R22 | Search with debounce against the API, pull-to-refresh | 400 ms debounce, server paging, pull-to-refresh — against the fake; real Open Library in Step 3 | Partial |
| R23 | Create / edit / delete with confirm; list updated from server answer | add (Book Details), edit (Reading Progress), delete with `ConfirmDialog`; list changes only from the repository answer — against the fake; MockAPI in Step 3 | Partial |
| R24 | Form with validation beside the field | Login and Reading Progress validate beside the field; cross-field rules in `progress_rules.dart` (tests) | Done |
| R25 | Navigation returns results; `mounted` / `null` checks; `PopScope` | `PopScope` asks before discarding edits (widget test); Save pops with the saved entry; callers rely on `LibraryModel`, not the result | Partial |
| R26 | Long action disabled while in flight (no double submit) | `BusyButton` on Sign in, Add, Save; `LibraryModel` refuses a second save in flight (test); photo button disabled while picking | Done |
| R27 | Adaptive layout from 600 px; external links | `LayoutBuilder` at 600 px in the shell (rail), Explore, My Library, Book Details, Statistics; no external links yet | Partial |
| R28 | Named routes, first route from stored token | `Routes` constants; first route from the stored token (widget tests `auth gate: …`) | Done |
| R29 | Token in secure storage; app opens signed in after restart | token saved to `flutter_secure_storage` on login, cleared on sign out (tests with an in-memory store); restart on a device not checked | Partial |
| R30 | Catalogue file cache with `fromCache` flag and save time | Open Library pages + details | Planned |
| R31 | Device permission flow: every `PermissionStatus`, own dialog → settings | `DevicePhotoSource`: camera permission asked at tap, every `PermissionStatus` mapped, own dialog → `openAppSettings()`, cancel; CAMERA in manifest, iOS usage strings; tested with a fake source — not run on a device | Partial |
| R32 | Files in documents dir, paths/settings in prefs, survive restart | photo copied to the documents directory by `PhotoStore`, path and settings in prefs (tests); restart on a device not checked | Partial |
| R33 | `docs/packages.md`; `pubspec.lock` committed | `docs/packages.md`; `pubspec.lock` committed | Done |
| R34 | Folder structure `core/`, `features/<name>`, tests mirror `lib/`; `build()` ≤ 60 lines | `lib/core`, `lib/features/<name>`, `test/` mirrors `lib/`; longest `build()` 50 lines | Done |
| R35 | Tests run offline and green | 88 tests, offline, `00:14 +88: All tests passed!` (2026-12-12) | Done |
| R36 | Every named rule has a red-if-broken test | rules with tests: page ≤ total, finished = all pages, rating needs a started book, notes ≤ 500, failed delete keeps the entry, one save at a time, stale search answer dropped; not yet checked red by breaking them | Partial |
| R37 | `flutter analyze` 0, `dart format .` clean | `flutter analyze`: No issues found; `dart format .`: 0 changed (2026-12-12) | Done |
| R38 | No `print()`; `log()` in debug; `docs/trace.md` with a real trace | no `print()`; `log()` only; `docs/trace.md` later | Partial |
| R39 | Own applicationId, name, version | applicationId `com.bakdaulet.booktrack`; version `0.1.0+1`; name and icon later | Partial |
| R40 | Own keystore, secrets gitignored, signed release | — | Planned |
| R41 | `env/dev.json`, `env/prod.json`, About shows env | `lib/core/env.dart`, `env/dev.json`; `env/prod.json` and About later | Partial |
| R42 | Own icon, splash, name, platform permissions | CAMERA permission, iOS camera and photo-library strings; own icon, splash and name later | Partial |
| R43 | `--obfuscate --split-debug-info`, symbols archived per version; install on a real phone | — | Planned |
| R44 | GitHub Releases with the arm64 APK; fourteen-box checklist | v1.0.0, v1.1.0 | Planned |
| R45 | README: what it is, screenshots, run lines, architecture, tests, team, decisions | — | Planned |

## F1–F18 (Final Project, new or higher)

| F | Requirement (short) | How BookTrack meets it | API fit | Status |
|---|---|---|---|---|
| F1 | ≥ 3 features, each a folder with model, repository, ChangeNotifier, screens, tests; one owner each | `auth`, `catalogue`, `library`, `profile`, each with model(s), repository or source, ChangeNotifier, screens and tests; owners `_TBD_` | — | Partial |
| F2 | ≥ 7 reachable screens; sensible first launch | 8 screens; each is reached in a widget test (tabs, Book Details, Reading Progress, About, Login); empty library and empty Explore offer an action | — | Done |
| F3 | Auth gate: login → secure token → opens signed in → sign out → 401 → login | login → token in secure storage → opens signed in → sign out with confirm clears it (widget tests); 401 → login not yet | OK: real 401 from `/auth/me` | Partial |
| F4 | Growing list via the API's own paging or query | search-as-you-type with debounce and server paging in `SearchModel` (tests) — against the fake | OK: server paging + `numFound` | Partial |
| F5 | One screen joins both resources in a model, with a test | `LibraryStats.compute` joins entries with catalogue books (page counts, subjects); test `F5: joins entries with catalogue books`; shown on Statistics | OK: join by `workKey` | Done |
| F6 | Two screens change at 600 px (`LayoutBuilder`); dark mode; largest font usable | `LayoutBuilder` at 600 px: shell (bar → rail), Explore and My Library (1 → 2–3 columns), Book Details (cover beside text), Statistics (2 → 4 cards); dark mode through the theme (test); textScale 2 tests on My Library and Profile | — | Done |
| F7 | Confirm destructive actions; disable long actions; four states everywhere; forms validate and survive keyboard | delete, sign out and discard ask; Sign in, Add, Save and photo disabled while running; Explore, My Library, Statistics have four states; forms validate beside fields inside scroll views | — | Done |
| F8 | Public API + CRUD backend, base URL in `TEAM.md`; only `http` | Open Library + MockAPI `https://6b1af0e311ecea21e8b6c632.mockapi.io/api/v1/entries` (in `TEAM.md`) | OK — checked in Postman | Planned |
| F9 | Catalogue offline from file cache with stale banner; honest offline collection view; retry restores both | file cache | OK | Planned |
| F10 | Each `ApiException` → specific message (401, 404, 5xx, offline, bad response) | `ErrorView` switch | 401: DummyJSON real, MockAPI via fake; 404: Open Library and MockAPI real; 5xx: fake | Planned |
| F11 | Runs end to end with `USE_FAKES=true`; deterministic fakes for every screen | fakes cover all eight screens (widget tests); the user ran Login and Explore with `USE_FAKES=true` on the emulator; the new screens are not run manually yet | — | Partial |
| F12 | ≥ 15 green tests < 15 s offline; widget test per feature + auth gate | 88 tests offline, runner time `00:14`, about 22 s wall time with compilation; widget tests for every feature and the auth gate | — | Partial |
| F13 | analyze 0, format clean, layer script empty, no `print`, no bare `!`, `build()` ≤ 60, no empty catch | analyze 0, format clean, layer script empty, no `print`, no `!`, longest `build()` 54 lines, no empty catch | — | Done |
| F14 | `docs/decisions.md`: 10–15 decisions with owner and rejected alternative | — | — | Planned |
| F15 | Releases v1.0.0 (week 15) and v1.1.0+ with arm64 APK, CHANGELOG, version bump | — | — | Planned |
| F16 | Own applicationId, icon, splash, name; signed; obfuscated; symbols per version; 14-box checklist | — | — | Planned |
| F17 | Installed on a real phone over mobile data; About shows version/mode/env/host; `docs/screenshot_about_release.png` | — | — | Planned (needs an Android phone) |
| F18 | README for a stranger + 2-minute screen recording | — | — | Planned |

## API checks in Postman (2026-12-11)

12 requests by the user, results in `docs/api-tests.md`. These are evidence for the proposal deliverable only; no requirement above changes status until the app implements it.

## API fit summary (checked 2026-12-11 with curl)

- Open Library `search.json?q=dune&page=2&limit=5&fields=…` → 200 with `numFound`, `docs[].author_name[]`, nullable `cover_i`, `first_publish_year`, `number_of_pages_median`. `works/{id}.json` → 200; unknown id → 404. Fits R13, R14, R22, R30, F4, F9, F10.
- DummyJSON `/auth/me` without a token → 401. Fits F3, F10 (401).
- MockAPI gives CRUD with 201/200 and 404 for missing ids, but **no auth (no 401)** and **no 5xx on demand** → these states are shown through the fake repositories (`failWith`), which the brief already requires (F11).
- Gaps: Open Library `description` is either a string or `{type, value}` — handled in `Book.fromJson` with a test; `subjects`/page count can be missing → `Statistics` must tolerate them.
