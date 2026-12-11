# Requirements: R1–R45 (Lab 2) and F1–F18 (Final Project)

Status legend: **Planned** — nothing built yet (proposal stage). Statuses are updated only after a check (test, analyzer, emulator or device run).

R1–R45 apply unchanged (Final Project brief, section 3). Their short titles below are taken from the Lab 2 requirement list as recorded in `lab2/docs/requirements.md`; the Lab 2 brief is the authoritative wording.

## R1–R45 (Lab 2, unchanged)

| R | Requirement (short) | How BookTrack meets it | Status |
|---|---|---|---|
| R1 | `TEAM.md`: owners, reviewers, backend, decisions | `TEAM.md` (owners `_TBD_` until the pair is formed) | Planned |
| R2 | Pull requests reviewed by the partner | branch + PR per change | Planned |
| R3 | `git shortlog -sn`, both ≥ 35 %; meaningful commit messages | — | Planned |
| R4 | `CHANGELOG.md` matching the Releases | Keep a Changelog | Planned |
| R5 | One `ApiClient` in `core/api` | reused from Lab 2 `core/` | Planned |
| R6 | Sealed `ApiException` family, exhaustive switch to the UI | reused from Lab 2 `core/` | Planned |
| R7 | Abstract repository + `Http…` + `Fake…` per resource (`failWith`, `delay`) | books, entries, auth, profile | Planned |
| R8 | Real CRUD against the backend (POST 201, PUT, DELETE) | MockAPI `entries` | Planned |
| R9 | Token only where needed; models carry no token | DummyJSON token → secure storage | Planned |
| R10 | `package:http` only in `core/api`; `tool/check_layers.sh` empty | reused layer script | Planned |
| R11 | Request logging in debug only, no headers | `ApiClient._log` | Planned |
| R12 | No late answers after dispose / stale requests dropped | generation counter in search and detail models | Planned |
| R13 | Immutable models, `copyWith`, `fromJson`/`toJson`, nested JSON | `Book` (authors, description object), `LibraryEntry` | Planned |
| R14 | Safe JSON reading: `num` → int/double, nullable, no `!` | `json_read` helpers from `core/` | Planned |
| R15 | `FormatException` → `BadResponseException` with the field | in repositories | Planned |
| R16 | Derived values as getters | `progressPercent`, `pagesLeft`, `isFinished` | Planned |
| R17 | One `ChangeNotifier` per feature, repository via constructor | — | Planned |
| R18 | `select` for narrow rebuilds | library badge, profile photo | Planned |
| R19 | Wiring only in `main.dart`; `USE_FAKES` switch | — | Planned |
| R20 | Settings model on prefs, loaded before `runApp` | theme, default shelf | Planned |
| R21 | Four states: loading, error, empty, data (+ offline banner) | shared widgets in `core/widgets` | Planned |
| R22 | Search with debounce against the API, pull-to-refresh | Open Library `q=` + 400 ms debounce | Planned |
| R23 | Create / edit / delete with confirm; list updated from server answer | My Library, Reading Progress | Planned |
| R24 | Form with validation beside the field | Reading Progress, Login | Planned |
| R25 | Navigation returns results; `mounted` / `null` checks; `PopScope` | Progress form | Planned |
| R26 | Long action disabled while in flight (no double submit) | `BusyButton` | Planned |
| R27 | Adaptive layout from 600 px; external links | grid / two-pane; Open Library page link | Planned |
| R28 | Named routes, first route from stored token | auth gate | Planned |
| R29 | Token in secure storage; app opens signed in after restart | DummyJSON | Planned |
| R30 | Catalogue file cache with `fromCache` flag and save time | Open Library pages + details | Planned |
| R31 | Device permission flow: every `PermissionStatus`, own dialog → settings | camera for profile photo | Planned |
| R32 | Files in documents dir, paths/settings in prefs, survive restart | profile photo | Planned |
| R33 | `docs/packages.md`; `pubspec.lock` committed | — | Planned |
| R34 | Folder structure `core/`, `features/<name>`, tests mirror `lib/`; `build()` ≤ 60 lines | — | Planned |
| R35 | Tests run offline and green | target ≥ 15 (F12) | Planned |
| R36 | Every named rule has a red-if-broken test | rules listed in `docs/decisions.md` | Planned |
| R37 | `flutter analyze` 0, `dart format .` clean | — | Planned |
| R38 | No `print()`; `log()` in debug; `docs/trace.md` with a real trace | — | Planned |
| R39 | Own applicationId, name, version | `kz.bakdaulet.booktrack` (proposed) | Planned |
| R40 | Own keystore, secrets gitignored, signed release | — | Planned |
| R41 | `env/dev.json`, `env/prod.json`, About shows env | — | Planned |
| R42 | Own icon, splash, name, platform permissions | — | Planned |
| R43 | `--obfuscate --split-debug-info`, symbols archived per version; install on a real phone | — | Planned |
| R44 | GitHub Releases with the arm64 APK; fourteen-box checklist | v1.0.0, v1.1.0 | Planned |
| R45 | README: what it is, screenshots, run lines, architecture, tests, team, decisions | — | Planned |

## F1–F18 (Final Project, new or higher)

| F | Requirement (short) | How BookTrack meets it | API fit | Status |
|---|---|---|---|---|
| F1 | ≥ 3 features, each a folder with model, repository, ChangeNotifier, screens, tests; one owner each | `auth`, `catalogue`, `library`, `profile` | — | Planned |
| F2 | ≥ 7 reachable screens; sensible first launch | 8 screens; empty My Library → "Explore books" | — | Planned |
| F3 | Auth gate: login → secure token → opens signed in → sign out → 401 → login | DummyJSON `/auth/login`, `/auth/me` | OK: real 401 from `/auth/me` | Planned |
| F4 | Growing list via the API's own paging or query | Open Library `search.json?q=&page=&limit=` | OK: server paging + `numFound` | Planned |
| F5 | One screen joins both resources in a model, with a test | Statistics / My Library: entry + `Book` subjects/cover | OK: join by `workKey` | Planned |
| F6 | Two screens change at 600 px (`LayoutBuilder`); dark mode; largest font usable | Explore (grid), My Library (two-pane) | — | Planned |
| F7 | Confirm destructive actions; disable long actions; four states everywhere; forms validate and survive keyboard | delete entry, sign out | — | Planned |
| F8 | Public API + CRUD backend, base URL in `TEAM.md`; only `http` | Open Library + MockAPI `https://6b1af0e311ecea21e8b6c632.mockapi.io/api/v1/entries` (in `TEAM.md`) | OK — checked in Postman | Planned |
| F9 | Catalogue offline from file cache with stale banner; honest offline collection view; retry restores both | file cache | OK | Planned |
| F10 | Each `ApiException` → specific message (401, 404, 5xx, offline, bad response) | `ErrorView` switch | 401: DummyJSON real, MockAPI via fake; 404: Open Library and MockAPI real; 5xx: fake | Planned |
| F11 | Runs end to end with `USE_FAKES=true`; deterministic fakes for every screen | `Fake…Repository` per resource | — | Planned |
| F12 | ≥ 15 green tests < 15 s offline; widget test per feature + auth gate | — | — | Planned |
| F13 | analyze 0, format clean, layer script empty, no `print`, no bare `!`, `build()` ≤ 60, no empty catch | — | — | Planned |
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
