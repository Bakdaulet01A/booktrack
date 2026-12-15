# Requirements: R1–R45 (Lab 2) and F1–F18 (Final Project)

Status legend: **Done** — in code and checked (tests, analyzer); **Partial** — some parts done and checked; **Planned** — not built yet. Statuses change only after a check.

Stage: v1.1.0 in progress (2026-12-15): R12, R25, R27, R36, F12 (exam suite) closed in code; R29 and F9 checked on the emulator; R38, F14, R45 documented; not released. Re-audit: `docs/audit-v1.0.0.md`. v1.0.0 published 2026-12-12. No install on a physical phone yet.

R1–R45 apply unchanged (Final Project brief, section 3). Their short titles below are taken from the Lab 2 requirement list as recorded in `lab2/docs/requirements.md`; the Lab 2 brief is the authoritative wording.

**Count (2026-12-15): 63 requirements — Done 53 · Partial 7 · Planned 3.** (The earlier 21 + 23 + 18 = 62 missed F17, whose status read "Planned (needs an Android phone)".)

## R1–R45 (Lab 2, unchanged)

| R | Requirement (short) | How BookTrack meets it | Status |
|---|---|---|---|
| R1 | `TEAM.md`: owners, reviewers, backend, decisions | `TEAM.md` (owners `_TBD_` until the pair is formed) | Planned |
| R2 | Pull requests reviewed by the partner | branch + PR per change | Planned |
| R3 | `git shortlog -sn`, both ≥ 35 %; meaningful commit messages | — | Planned |
| R4 | `CHANGELOG.md` matching the Releases | `CHANGELOG.md` (Keep a Changelog style); the 1.0.0+2 entry matches GitHub Release v1.0.0 | Done |
| R5 | One `ApiClient` in `core/api` | one `ApiClient` class in `core/api`, one instance per host (Open Library, MockAPI, DummyJSON); headers, timeout and 401 hook tested | Done |
| R6 | Sealed `ApiException` family, exhaustive switch to the UI | `api_exception.dart` (6 subclasses); exhaustive switch in `core/widgets/error_view.dart`, used by Explore and Login | Done |
| R7 | Abstract repository + `Http…` + `Fake…` per resource (`failWith`, `delay`) | interface + `Http…` + `Fake…` for books, entries and auth; fakes have `failWith` and `delay`; `CachingBookRepository` wraps the Http catalogue | Done |
| R8 | Real CRUD against the backend (POST 201, PUT, DELETE) | `HttpEntryRepository`: GET, POST (expects 201), PUT, DELETE (expects 200) with MockClient tests; create, update and delete from the app against MockAPI confirmed by the server state (user, emulator, real mode, 2026-12-12, screenshots 13–15) | Done |
| R9 | Token only where needed; models carry no token | only the DummyJSON client gets `SecureStore`; tests check no `Authorization` header to Open Library and MockAPI; `AuthUser` has no token | Done |
| R10 | `package:http` only in `core/api`; `tool/check_layers.sh` empty | no `package:http` outside `core/api`; `tool/check_layers.sh` prints nothing | Done |
| R11 | Request logging in debug only, no headers | `ApiClient._log`: method, path, status, time, debug only, never headers | Done |
| R12 | No late answers after dispose / stale requests dropped | generation counter in `SearchModel`; `_disposed` guard in the BookDetails, Search, Library, Stats and Profile notifiers (`AuthModel` and `SettingsModel` live as long as the app); tests: a late older search answer is dropped, answers after `dispose()` are dropped for BookDetails, Search (incl. a pending debounce), Library, Stats and Profile models, and leaving Book Details while it loads raises no error; removing either guard turns these tests red (`docs/rule-tests.md`) | Done |
| R13 | Immutable models, `copyWith`, `fromJson`/`toJson`, nested JSON | `Book` (search / work / cache JSON, `description` string or object), `LibraryEntry`; `copyWith`, round-trip tests | Done |
| R14 | Safe JSON reading: `num` → int/double, nullable, no `!` | `json_read.dart`; `num` → `toInt`, nullable reads, no `!` | Done |
| R15 | `FormatException` → `BadResponseException` with the field | `parseBody` turns `FormatException` / `TypeError` into `BadResponseException("entries: field \"title\" …")` and logs the field (tests for wrong type, missing field, wrong shape) | Done |
| R16 | Derived values as getters | `LibraryEntry.progress`, `pagesLeft`, `isFinished`; `LibraryModel.readingCount`, `visibleEntries`; `LibraryStats` | Done |
| R17 | One `ChangeNotifier` per feature, repository via constructor | `AuthModel`, `SearchModel`, `LibraryModel`, `SettingsModel`, repository through the constructor | Done |
| R18 | `select` for narrow rebuilds | `select` in `BookTrackApp` (appearance), `HomeShell` (reading badge), `ShelfFilter`, `ReadingProgressScreen` (saving), `SearchField` | Done |
| R19 | Wiring only in `main.dart`; `USE_FAKES` switch | `main.dart` alone picks `_fakes()` or `_real()` by `Env.useFakes`; both modes run by the user on the emulator (`docs/manual-checks.md`) | Done |
| R20 | Settings model on prefs, loaded before `runApp` | `SettingsModel(prefs)`, prefs loaded before `runApp`; test `a changed appearance survives a restart` | Done |
| R21 | Four states: loading, error, empty, data (+ offline banner) | `LoadingView`, `ErrorView`, `EmptyView`; Explore, My Library and Statistics have the four states (widget tests) | Done |
| R22 | Search with debounce against the API, pull-to-refresh | 400 ms debounce, Open Library paging (`page`, `limit`, `fields`), pull-to-refresh; search and paging in the app against the real API reported by the user (2026-12-12) | Done |
| R23 | Create / edit / delete with confirm; list updated from server answer | add, edit, delete with confirm, list changed only from the repository answer; done in the app against MockAPI (user, emulator, real mode, 2026-12-12, screenshots 13–15) | Done |
| R24 | Form with validation beside the field | Login and Reading Progress validate beside the field; cross-field rules in `progress_rules.dart` (tests) | Done |
| R25 | Navigation returns results; `mounted` / `null` checks; `PopScope` | Reading Progress pops with the saved entry; `openProgress` (My Library and Book Details) awaits it, checks `context.mounted` and shows "Saved: … — N of M pages"; Back, discard and a failed save return nothing (widget tests); the message seen on the emulator (2026-12-15, screenshot 19); `mounted` checks after every awaited call that uses context | Done |
| R26 | Long action disabled while in flight (no double submit) | `BusyButton` on Sign in, Add, Save; `LibraryModel` refuses a second save in flight (test); photo button disabled while picking | Done |
| R27 | Adaptive layout from 600 px; external links | "Open in Open Library" on Book Details → `https://openlibrary.org{workKey}` through `LinkOpener` (`url_launcher`, external browser); no browser or a platform error → SnackBar with the link; widget tests (opens the right link; failure message) and platform tests (true, false, exception); the browser opened the book's page on the emulator (2026-12-15, screenshot 20) | Done |
| R28 | Named routes, first route from stored token | `Routes` constants; first route from the stored token (widget tests `auth gate: …`) | Done |
| R29 | Token in secure storage; app opens signed in after restart | DummyJSON token in secure storage, sent only to `/auth/me`, cleared on sign out and on any 401 (widget tests); real sign-in in the release reported by the user; reopening signed in after the app was closed fully confirmed by the user on the emulator (2026-12-15, `docs/manual-checks.md`) and by widget tests (`auth gate`) | Done |
| R30 | Catalogue file cache with `fromCache` flag and save time | `FileCache` (documents directory, `savedAt`, broken file = miss) + `CachingBookRepository`; tests; offline Explore with "Saved 12 Dec, 11:03" seen on the emulator (screenshot 16) | Done |
| R31 | Device permission flow: every `PermissionStatus`, own dialog → settings | `DevicePhotoSource`: request at tap, every `PermissionStatus`, own dialog → `openAppSettings()`, cancel; checked by the user on the emulator (request, deny, permanent denial, Open settings, photo). iOS not built (Windows) | Done |
| R32 | Files in documents dir, paths/settings in prefs, survive restart | photo copied to the documents directory, path and settings in prefs; the user saw photo, Dark mode and the Reading shelf kept after a restart | Done |
| R33 | `docs/packages.md`; `pubspec.lock` committed | `docs/packages.md`; `pubspec.lock` committed | Done |
| R34 | Folder structure `core/`, `features/<name>`, tests mirror `lib/`; `build()` ≤ 60 lines | `lib/core`, `lib/features/<name>`, `test/` mirrors `lib/`; longest `build()` 54 lines (`entry_tile.dart`) | Done |
| R35 | Tests run offline and green | 150 tests, offline; `00:08`–`00:12 +150: All tests passed!` (2026-12-13) | Done |
| R36 | Every named rule has a red-if-broken test | `tool/rule_mutations.py` broke 17 named rules one at a time and restored them: 17 of 17 turned at least one test red, tree unchanged afterwards (`docs/rule-tests.md`, 2026-12-13); three gaps it found were fixed with new or stronger tests | Done |
| R37 | `flutter analyze` 0, `dart format .` clean | `flutter analyze`: No issues found; `dart format .`: 0 changed (2026-12-12) | Done |
| R38 | No `print()`; `log()` in debug; `docs/trace.md` with a real trace | no `print()` in `lib/`; `ApiClient` logs only in debug (`kDebugMode`), never headers; `docs/trace.md`: real output of a planted `as int` crash in `LibraryEntry.fromJson` (message, first own frame `library_entry.dart 39:23`, path), recorded 2026-12-15 and restored | Done |
| R39 | Own applicationId, name, version | applicationId `com.bakdaulet.booktrack`, versionName `1.0.0`, versionCode 2 (+1000 × ABI in split APKs), label BookTrack — read from the signed APKs with `aapt2` (`docs/release.md`) | Done |
| R40 | Own keystore, secrets gitignored, signed release | own keystore `booktrack-upload.jks` outside the repo; `key.properties` and `*.jks` ignored, history scanned; `apksigner` verifies all release APKs and the certificate SHA-256 equals the keystore's (`docs/release.md`) | Done |
| R41 | `env/dev.json`, `env/prod.json`, About shows env | `lib/core/env.dart` reads every define; `env/dev.json` (fakes), `env/prod.json` (real hosts); About shows mode, build (`kReleaseMode`), environment (`local (no env file)` without an env file) and hosts; `test/core/env_test.dart`; release `libapp.so` checked for ENV=prod by `tool/verify_apk.sh` | Done |
| R42 | Own icon, splash, name, platform permissions | INTERNET and CAMERA in the release manifest (test guards them), iOS camera and photo-library strings; original icon, adaptive icon, splash incl. Android 12, name BookTrack; release installed and run on the emulator (screenshot 18) | Done |
| R43 | `--obfuscate --split-debug-info`, symbols archived per version; install on a real phone | v1.0.0 built with `--obfuscate --split-debug-info=symbols/1.0.0+2`; symbols archived read-only in `release_archive/v1.0.0`; install on a real phone not done | Partial |
| R44 | GitHub Releases with the arm64 APK; fourteen-box checklist | GitHub Release v1.0.0 published 2026-12-12 with the three signed APKs (arm64 included) and `SHA256SUMS`; downloads checked against the archive hashes (2026-12-13); 14-box checklist: 13 done, box 13 (physical phone) open | Partial |
| R45 | README: what it is, screenshots, run lines, architecture, tests, team, decisions | README: what it is, four app screenshots (Explore offline, My Library after saving, My Library offline, About of the release), install and run lines, services, tests and the exam suite, architecture, team (one member, partner not assigned), link to `docs/decisions.md`, release, what is not done | Done |

## F1–F18 (Final Project, new or higher)

| F | Requirement (short) | How BookTrack meets it | API fit | Status |
|---|---|---|---|---|
| F1 | ≥ 3 features, each a folder with model, repository, ChangeNotifier, screens, tests; one owner each | `auth`, `catalogue`, `library`, `profile`, each with model(s), repository or source, ChangeNotifier, screens and tests; owners `_TBD_` | — | Partial |
| F2 | ≥ 7 reachable screens; sensible first launch | 8 screens; each is reached in a widget test (tabs, Book Details, Reading Progress, About, Login); empty library and empty Explore offer an action | — | Done |
| F3 | Auth gate: login → secure token → opens signed in → sign out → 401 → login | login → token in secure storage → opens signed in → sign out with confirm clears it; any 401 → `Session.expire()` → token cleared, login opened (widget test `F3: a 401 from /auth/me …`) | OK: real 401 from `/auth/me` | Done |
| F4 | Growing list via the API's own paging or query | search-as-you-type (400 ms debounce) against Open Library `q` with its own `page`/`limit`; next page near the end of the list; paging checked read-only against the real API | OK: server paging + `numFound` | Done |
| F5 | One screen joins both resources in a model, with a test | `LibraryStats.compute` joins entries with catalogue books (page counts, subjects); test `F5: joins entries with catalogue books`; shown on Statistics | OK: join by `workKey` | Done |
| F6 | Two screens change at 600 px (`LayoutBuilder`); dark mode; largest font usable | `LayoutBuilder` at 600 px: shell (bar → rail), Explore and My Library (1 → 2–3 columns), Book Details (cover beside text), Statistics (2 → 4 cards); dark mode through the theme (test); textScale 2 tests on My Library and Profile | — | Done |
| F7 | Confirm destructive actions; disable long actions; four states everywhere; forms validate and survive keyboard | delete, sign out and discard ask; Sign in, Add, Save and photo disabled while running; Explore, My Library, Statistics have four states; forms validate beside fields inside scroll views | — | Done |
| F8 | Public API + CRUD backend, base URL in `TEAM.md`; only `http` | Open Library (catalogue) + MockAPI `entries` (collection), base URL in `TEAM.md` and `env/prod.json`; only `http` through `ApiClient` | OK — checked in Postman | Done |
| F9 | Catalogue offline from file cache with stale banner; honest offline collection view; retry restores both | catalogue: file cache + offline banner with the save time + Retry; collection: last loaded list + last error + Retry (widget tests); on the emulator in airplane mode My Library kept the last list with the error and Retry, and Retry online removed the banner and kept the book and progress (2026-12-15, screenshots 21–22); offline Explore seen earlier (screenshot 16) | OK | Done |
| F10 | Each `ApiException` → specific message (401, 404, 5xx, offline, bad response) | 401 → login; 404 → "no longer in the catalogue, Go back"; 5xx → message with the status + Retry; no connection → offline view; bad response → generic message and a `log()` with the field (tests) | 401: DummyJSON real, MockAPI via fake; 404: Open Library and MockAPI real; 5xx: fake | Done |
| F11 | Runs end to end with `USE_FAKES=true`; deterministic fakes for every screen | `USE_FAKES=true` runs every screen on deterministic fakes; the user ran all eight screens this way on the emulator (`docs/manual-checks.md`) | — | Done |
| F12 | ≥ 15 green tests < 15 s offline; widget test per feature + auth gate | Exam suite `flutter test --no-pub --tags exam test/exam_suite.dart`: 25 existing tests, widget tests for every feature and the auth gate, all 17 named rules caught (`docs/rule-tests-exam.md`), network blocked; whole command 6.1 / 6.4 / 6.3 s (2026-12-14). Full suite (150 tests): 12.3–12.6 s on 2026-12-14, 13.9–17.7 s on 2026-12-13, so not reliably under 15 s. The teacher has not said whether the limit covers the whole suite; if it does, F12 is Partial. Details: `docs/test-suites.md` | — | Done (exam suite) |
| F13 | analyze 0, format clean, layer script empty, no `print`, no bare `!`, `build()` ≤ 60, no empty catch | analyze 0, format clean, layer script empty, no `print`, no `!`, longest `build()` 54 lines, no empty catch | — | Done |
| F14 | `docs/decisions.md`: 10–15 decisions with owner and rejected alternative | `docs/decisions.md`: 15 decisions, each with where it lives in the code, the rejected alternative and why; owner of all is Bakdaulet Absatarov, because no partner is assigned (no second reviewer) | — | Done |
| F15 | Releases v1.0.0 (week 15) and v1.1.0+ with arm64 APK, CHANGELOG, version bump | v1.0.0 published on GitHub Releases with the arm64 APK, `CHANGELOG.md`, version 1.0.0+2; v1.1.0 not started | — | Partial |
| F16 | Own applicationId, icon, splash, name; signed; obfuscated; symbols per version; 14-box checklist | own applicationId, icon, adaptive icon, splash, name; signed with own key; obfuscated; symbols per version; checklist 13 of 14 (`docs/release.md`), box 13 = physical phone | — | Partial |
| F17 | Installed on a real phone over mobile data; About shows version/mode/env/host; `docs/screenshot_about_release.png` | About shows version, mode, build, environment and hosts — release 1.0.0 (4002) seen on the emulator (`docs/postman/18_release_v1.0.0_about.png`); install on a physical phone over mobile data and `docs/screenshot_about_release.png` not done | — | Partial |
| F18 | README for a stranger + 2-minute screen recording | README written for a stranger (what it does, install the APK, demo account, run, services, tests, limits); the 2-minute screen recording is not made | — | Partial |

## API checks in Postman (2026-12-11)

12 requests by the user, results in `docs/api-tests.md`. These are evidence for the proposal deliverable only; no requirement above changes status until the app implements it.

## API fit summary (checked 2026-12-11 with curl)

- Open Library `search.json?q=dune&page=2&limit=5&fields=…` → 200 with `numFound`, `docs[].author_name[]`, nullable `cover_i`, `first_publish_year`, `number_of_pages_median`. `works/{id}.json` → 200; unknown id → 404. Fits R13, R14, R22, R30, F4, F9, F10.
- DummyJSON `/auth/me` without a token → 401. Fits F3, F10 (401).
- MockAPI gives CRUD with 201/200 and 404 for missing ids, but **no auth (no 401)** and **no 5xx on demand** → these states are shown through the fake repositories (`failWith`), which the brief already requires (F11).
- Gaps: Open Library `description` is either a string or `{type, value}` — handled in `Book.fromJson` with a test; `subjects`/page count can be missing → `Statistics` must tolerate them.
