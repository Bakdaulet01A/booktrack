# BookTrack — Final Project Proposal

**Status:** approved by the instructor — as reported by Bakdaulet Absatarov on 2026-12-12; the approval date and any written evidence are not stored here. From now on, scope changes are agreed in writing in this file (see *Scope changes* at the end).

## The user and the sentence

A university student who reads for study and for pleasure **finds a book in the Open Library catalogue, adds it to a personal library and tracks how many pages are read until it is finished.**

## Features (each a folder under `lib/features/`, one owner each — see `TEAM.md`)

| Feature | What it does | Owner |
|---|---|---|
| `auth` | DummyJSON login, token in secure storage, auth gate, sign out, 401 → login | _TBD_ |
| `catalogue` | Open Library search-as-you-type (debounced, server paging), book details, file cache + stale banner | _TBD_ |
| `library` | MockAPI CRUD of library entries, reading progress, statistics (join of entry + catalogue book) | _TBD_ |
| `profile` | Profile with camera/gallery photo, settings (theme, default shelf), About | _TBD_ |

## Screens (8)

| # | Screen | Shows | States |
|---|---|---|---|
| 1 | Login | username/password form, validation beside fields | idle · busy · error |
| 2 | Explore Books | search field + infinite list of Open Library results (grid ≥ 600 px) | loading · error · empty (with action) · data · stale (offline cache) |
| 3 | Book Details | cover, authors, year, description, subjects; "Add to library" | loading · error (404 → "gone, go back") · data |
| 4 | My Library | user's entries with status chips (Want / Reading / Finished) and progress bars (two-pane ≥ 600 px) | loading · error · empty → "Explore books" · data · offline |
| 5 | Reading Progress | form: current page, total pages, status, rating, notes; delete with confirmation | idle · busy · validation error · server error |
| 6 | Statistics | books per status, pages read, finished this month, top subjects (joined with catalogue) | loading · error · empty · data |
| 7 | Profile | name/e-mail from DummyJSON, photo, settings, sign out (confirm) | loading · error · data |
| 8 | About | version, mode (fake/real), environment, hosts | static |

## Data

- **Catalogue (public, read-only):** Open Library — `GET /search.json?q=&page=&limit=&fields=…` (server paging, `numFound`), `GET /works/{id}.json` (detail, 404 for unknown ids), covers from `covers.openlibrary.org/b/id/{cover_i}-M.jpg`. No key required.
- **Collection (CRUD):** MockAPI.io resource `entries` at `https://6b1af0e311ecea21e8b6c632.mockapi.io/api/v1/entries` — `GET/POST /entries`, `GET/PUT/DELETE /entries/{id}` (404 for a missing id). The free MockAPI project is shared with Lab 2 (`trips`); the two resources are independent.
- **Auth:** DummyJSON — `POST /auth/login` (accessToken), `GET /auth/me` (401 with a bad/expired token).
- **Model 1 — `Book`** (catalogue): `workKey`, `title`, `authors: List<String>` (nested array), `coverId?`, `firstPublishYear?`, `pageCount?`, `description?` (string **or** nested `{type, value}` object), `subjects: List<String>` (may be missing).
- **Model 2 — `LibraryEntry`** (collection): `id`, `workKey`, `title`, `author?`, `coverId?`, `status` (`want` / `reading` / `finished`), `currentPage`, `totalPages?`, `rating?` (1–5), `notes?`, `startedAt?`, `finishedAt?`, `updatedAt`.
- **API checks:** 12 Postman requests on 2026-12-11 — `docs/api-tests.md`.
- **Join (F5):** `LibraryEntry` + its `Book` (cover, subjects, page count) on My Library and Statistics, done in a model, with a test.

## Storage and device

- Access token → `flutter_secure_storage`.
- Theme, default shelf filter, last search query, profile photo path → `SharedPreferences`.
- Last catalogue pages and opened book details → JSON file cache in the documents directory, with the save time (stale banner).
- Profile photo file → documents directory.
- **Device feature:** camera / gallery for the profile photo via `image_picker`, permissions via `permission_handler` (deny, permanent denial → own dialog → app settings).

## Split

Preliminary, owners are `_TBD_` until the pair is formed — see `TEAM.md`. Shared code (`core/`, release, `TEAM.md`) will be split so that neither person is below 35 % in `git shortlog -sn`.

## Risks

1. **Open Library is slow or rate-limits (it asks clients for a User-Agent and moderate traffic).** → Set a descriptive generic `User-Agent`, request only the needed `fields`, debounce 400 ms, cache pages to file; demo with `USE_FAKES=true` if the network is down.
2. **MockAPI does not check tokens, so it never returns 401; the free plan limits resources.** → Get the real 401 from DummyJSON `/auth/me` at app start; cover 401 from the collection with the fake repository (`failWith`); keep one resource (`entries`) and denormalise title/cover into it.

## Scope changes

_None yet._
