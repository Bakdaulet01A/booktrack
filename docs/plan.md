# Implementation plan — BookTrack

Nothing is built before `PROPOSAL.md` is approved. Order follows the brief: fake first, real second, release early.

## Step 0 — Proposal (week 12, now)
- [x] `PROPOSAL.md`, `TEAM.md` (preliminary), `docs/requirements.md`, this plan.
- [x] Instructor approval (reported by the student on 2026-12-12).
- [ ] Partner assigned → owners in `TEAM.md`.
- [ ] Separate GitHub repository for the pair.
- [x] MockAPI resource `entries` (`https://6b1af0e311ecea21e8b6c632.mockapi.io/api/v1/entries`, project shared with Lab 2 `trips`); base URL in `TEAM.md`.
- [x] Postman screenshots in `docs/postman/` — 12 checks, see `docs/api-tests.md`.
- [ ] Optional extra checks: DummyJSON login 400 (wrong password), `/auth/me` with an expired token, MockAPI `?page=&limit=`.

## Lessons from the API checks (apply in Step 1–3)
- MockAPI 404 body is the JSON string `"Not found"`, not an object — map by status first.
- MockAPI seed row (id 1) has generated values (`status: "status 1"`, `rating: 87`) — unknown status must not crash; delete or fix the row.
- `coverId: 0` means no cover — send `null` instead.
- `works/{id}.json` gives only author keys, not names — take names from the search result / the entry.
- Open Library 404 body `{"error":"notfound"}` was shown as Text — do not rely on the content type.
- `numFound` changed between two pages (4095 → 4096) — stop paging when a page returns fewer than `limit` docs.

## Step 1 — Skeleton (week 13) — done 2026-12-12
- [x] `flutter create` with applicationId `com.bakdaulet.booktrack` (Android, iOS).
- [x] Copied only `lib/core/` (API client, exceptions, JSON reads, secure store, theme, shared widgets) and `tool/check_layers.sh` from Lab 2; `env.dart` adapted; `env/dev.json`.
- [x] `main.dart` with MultiProvider; routes; auth gate from the stored token.
- [x] Models `Book`, `LibraryEntry`, `AuthUser`; round-trip and real-response tests.
- [x] Interfaces + deterministic `Fake…Repository` (`failWith`, `delay`) for books, entries, auth.
- [x] `AuthModel`, `SearchModel`, `LibraryModel`, `SettingsModel` with ≥ 2 tests each; Login and Explore (four states) with widget tests.
- [ ] `env/prod.json` (with the release work).
- [ ] Run on an emulator with `USE_FAKES=true` (manual check by the user).

## Step 2 — Screens against fakes (weeks 13–14) — done in code 2026-12-12
- [x] Book Details, My Library (filter, edit, delete with confirm), Reading Progress (validated form, PopScope), Statistics (join, F5), Profile (photo, appearance, default shelf, sign out), About (version, mode, env, hosts, licences).
- [x] Bottom navigation (rail from 600 px); own warm theme; dark mode; large-font tests.
- [x] Model and widget tests for every feature (88 tests).
- [ ] Manual run of the new screens on the emulator (user), including camera permission flows.
- [ ] Red-first check of the named rules (R36).

## Step 3 — Real APIs (week 14) — done in code 2026-12-12
- [x] `HttpBookRepository` (Open Library search with `page`/`limit`/`fields`, works, User-Agent), `HttpEntryRepository` (MockAPI CRUD, no token), `HttpAuthRepository` (DummyJSON login, `/auth/me`).
- [x] One `ApiClient` per host; only the DummyJSON client has the token; `Session` sends any 401 to login.
- [x] `FileCache` + `CachingBookRepository`: offline catalogue with the save time; offline banner; last loaded library list with the error.
- [x] `USE_FAKES` picks fakes or real repositories in `main.dart`; `env/dev.json`, `env/prod.json`.
- [x] MockClient tests for every repository and the 401 flow (117 tests); debug APK built with `env/prod.json`.
- [x] Read-only smoke run of the repositories against the real APIs (`docs/api-tests.md`).
- [ ] Run the app against the real APIs on the emulator (user): login, search, add, edit, delete, offline cache.

## Step 4 — Milestone v1.0.0 (week 15)
- ≥ 5 screens, ≥ 10 tests; keystore, signing, icon, splash; `--obfuscate --split-debug-info=symbols/1.0.0` (archive symbols!).
- GitHub Release v1.0.0 with arm64 APK; `CHANGELOG.md`.

## Step 5 — Final v1.1.0 (exam session)
- Full scope, profile photo with permissions, ≥ 15 tests < 15 s.
- `docs/decisions.md` (10–15), `docs/trace.md`, README with screenshots, team table, fourteen boxes, screen recording.
- Install on a real Android phone over mobile data → `docs/screenshot_about_release.png`.
- Final `TEAM.md` with `git shortlog -sn`.

## Open questions for the instructor / user
1. Partner — not assigned yet; R1–R3 and the 35 % rule depend on it.
2. A real Android phone for F17/R43 (Lab 2 had none).
3. Repository: a GitHub repository for the pair (the local repository in this folder exists since 2026-12-11; no remote yet).
