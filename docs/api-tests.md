# API tests in Postman

Run by the user on 2026-12-11 (Postman desktop, no account, no environment). Statuses below were read from each screenshot's response bar.

Base URLs:
- MockAPI (`entries`): `https://6b1af0e311ecea21e8b6c632.mockapi.io/api/v1/entries`
- Open Library: `https://openlibrary.org`
- DummyJSON: `https://dummyjson.com`

| # | Request | Expected | Actual | Notes | Screenshot |
|---|---|---|---|---|---|
| 1 | `GET /entries` | 200, array | **200 OK** | array; row id 1 is MockAPI generated data (`"status": "status 1"`, `"rating": 87`) | [01](postman/01_get_entries.png) |
| 2 | `POST /entries` (The Hobbit, `/works/OL893415W`, `reading`, 50/310) | 201 | **201 Created** | server assigned id 2; all fields echoed back; `coverId: 0` | [02](postman/02_post_entry.png) |
| 3 | `GET /entries/2` | 200 | **200 OK** | same object as created | [03](postman/03_get_entry_by_id.png) |
| 4 | `PUT /entries/2` (`currentPage: 150`, `notes`, `updatedAt`) | 200 | **200 OK** | partial body merged; other fields kept | [04](postman/04_put_entry.png) |
| 5 | `DELETE /entries/2` | 200 | **200 OK** | returns the deleted object | [05](postman/05_delete_entry.png) |
| 6 | `GET /entries/2` after delete | 404 | **404 Not Found** | body is the JSON string `"Not found"` | [06](postman/06_get_deleted_entry.png) |
| 7 | `GET /search.json?q=harry+potter&limit=5&page=1` | 200 | **200 OK** | `numFound: 4095`, `start: 0`, `docs[]` with `author_key[]` | [07](postman/07_openlibrary_search.png) |
| 8 | `GET /works/OL45804W.json` | 200 | **200 OK** | "Fantastic Mr Fox"; `authors[]` holds only `{author: {key}}`, no names | [08](postman/08_openlibrary_details.png) |
| 9 | `GET /search.json?q=harry+potter&limit=5&page=2` | 200, next page | **200 OK** | `start: 5` — server paging works; `numFound: 4096` (changed by 1 since #7) | [09](postman/09_openlibrary_pagination.png) |
| 10 | `GET /works/OL999999999W.json` | 404 | **404 Not Found** | body `{"error": "notfound", "key": "/works/OL999999999W"}`, shown by Postman as Text | [10](postman/10_openlibrary_404.png) |
| 11 | `POST /auth/login` (public DummyJSON demo user `emilys`, `expiresInMins: 30`) | 200, tokens | **200 OK** | `accessToken`, `refreshToken` (masked in the screenshot), user fields | [11](postman/11_dummyjson_login.png) |
| 12 | `GET /auth/me` without a token | 401 | **401 Unauthorized** | `{"message": "Access Token is required"}` | [12](postman/12_dummyjson_401.png) |

Result: 12 of 12 statuses as expected. Security check: no tokens visible in any screenshot. MockAPI and Open Library need none; #12 uses *No Auth*; in #11 both `accessToken` and `refreshToken` are fully masked by the user (checked on 2026-12-12). The password `emilyspass` is the public DummyJSON demo account, not a secret.

## What these checks cover

- MockAPI CRUD: list, create (201), read, update, delete, 404 after delete — input for R8, F8, F10 (404).
- Open Library: search, server paging, details, 404 — input for R22, F4, F10 (404).
- DummyJSON: login and 401 without a token — input for R29, F3, F10 (401).

These are API checks only. The requirements stay **Planned** in `docs/requirements.md` until the app implements and tests them.

## Not checked yet

- DummyJSON login with a wrong password (400).
- `/auth/me` with an expired token (401 for an expired, not a missing, token).
- MockAPI paging (`?page=&limit=`) and 5xx — 5xx will be covered by the fake repository.

## App repositories against the real APIs (read-only smoke run, 2026-12-12)

A temporary test (not committed) called the app's own repositories over the network. Nothing was written to MockAPI.

| Call | Result |
|---|---|
| `HttpBookRepository.search('tolkien', limit: 5)`, pages 1 and 2 | 200; `numFound` 2134; 5 books on page 1; page 2 starts with "The Return of the King" |
| `HttpBookRepository.details` of the first result | "The Hobbit", description present, 97 subjects |
| `HttpEntryRepository.fetchAll()` | 200, 0 entries (the resource was empty at that moment) |
| `HttpAuthRepository.login` (public demo user) + `me()` with the token | token received; `/auth/me` returned `emilys` |

## Server state after actions in the app (real mode, 2026-12-12)

Screenshots 13–15 are Postman `GET /api/v1/entries` requests made after creating, editing and deleting an entry in the app: 200 OK each time, with the new entry (page 50), the edited entry (page 150) and an empty list. Screenshot 16 is the app offline. See `docs/manual-checks.md`.

