# Manual checks

Only results reported by the user are recorded here.

## 2026-12-12 — fake-first skeleton, Pixel 7 (2) emulator, `USE_FAKES=true`

Reported by Bakdaulet Absatarov:

| Check | Result |
|---|---|
| App starts, Explore works | works |
| Query `Tolkien` | shows The Hobbit |
| Query `zzzzzz` | empty state shown |
| Query `error` | 503 error with Retry shown |
| Query `offline` | "No connection" shown |
| Login and sign out | work |
| Retry after an error recovers the list | **not confirmed separately** (covered only by the widget test `error: ServerException(503) shows the status and Retry works`) |

No screenshots were stored for this run.

## 2026-12-12 — all eight screens, emulator, `USE_FAKES=true`, debug build

Reported by Bakdaulet Absatarov (emulator model as in the first run; no screenshots stored):

| Check | Result |
|---|---|
| Login and sign out | works |
| Explore and search | works |
| Book Details | works |
| Add a book → shown in My Library | works |
| Reading Progress: The Hobbit 50 → 150 pages | saved |
| Statistics before delete | 4 books, 296 pages read |
| Delete Practice Book 3 with confirmation | deleted; Statistics updated to 3 books, 246 pages |
| Validation: 500 of 310 pages | message "At most 310 pages" |
| Camera: system request, deny, permanently denied, Open settings | works |
| Set a profile photo | works |
| After restart: photo, Dark mode, default shelf "Reading" kept | kept |
| About | version 0.1.0 (1), fake data, debug, local, the three API hosts |

Not reported in this run (so not marked as checked): Retry after an error, discard-changes dialog, gallery pick, layout at 600 px or wider, the largest system font, real APIs.
