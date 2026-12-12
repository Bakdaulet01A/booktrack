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
