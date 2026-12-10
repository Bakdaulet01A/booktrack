# Implementation plan — BookTrack

Nothing is built before `PROPOSAL.md` is approved. Order follows the brief: fake first, real second, release early.

## Step 0 — Proposal (week 12, now)
- [x] `PROPOSAL.md`, `TEAM.md` (preliminary), `docs/requirements.md`, this plan.
- [ ] Instructor approval; partner assigned → owners in `TEAM.md`.
- [ ] Separate GitHub repository for the pair.
- [ ] MockAPI project with resource `entries`; base URL → `TEAM.md`.
- [ ] Postman screenshots of both APIs in `docs/postman/` (Open Library search/detail/404, MockAPI GET/POST/PUT/DELETE/404, DummyJSON login 200/400 and `/auth/me` 401).

## Step 1 — Skeleton (week 13)
- `flutter create` with `kz.bakdaulet.booktrack` (proposed).
- Copy **only** `lib/core/` and `tool/check_layers.sh` from Lab 2; remove Lab 2-specific parts; `env/dev.json`, `env/prod.json`.
- `main.dart` wiring with `USE_FAKES`; routes; auth gate.
- Models `Book`, `LibraryEntry`, `AuthUser` with `fromJson`/`toJson`/`copyWith` + round-trip tests.
- Abstract repository + `Fake…Repository` (deterministic, `failWith`, `delay`) for books, entries, auth.

## Step 2 — Screens against fakes (weeks 13–14)
- ChangeNotifiers with two tests each: `AuthModel`, `SearchModel`, `BookDetailModel`, `LibraryModel`, `ProgressFormModel`, `StatsModel`, `ProfileModel`, `SettingsModel`.
- Explore Books with four states first, then Details, My Library, Reading Progress, Statistics (join, F5), Profile, About.
- Adaptive layouts at 600 px, dark mode, large font check.

## Step 3 — Real APIs (week 14)
- `HttpBookRepository` (Open Library, paging + debounce + User-Agent), `HttpEntryRepository` (MockAPI CRUD), `HttpAuthRepository` (DummyJSON).
- File cache for catalogue + stale banner; offline view for the collection.
- Error mapping F10; tests for each exception on screen.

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
3. Repository: a new GitHub repository for the pair (this folder is currently inside the `hello` repo).
