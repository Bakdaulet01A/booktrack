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

## 2026-12-12 — fake mode and real mode, emulator, debug build

Reported by Bakdaulet Absatarov: the manual checks in fake mode (`env/dev.json`) and real mode (`env/prod.json`) are complete. Reported as working:

| Check | Result |
|---|---|
| Authorization (DummyJSON in real mode) | works |
| Book search (Open Library) | works |
| Pagination of search results | works |
| CRUD of library entries (MockAPI in real mode) | works |
| Offline cache with the save time | works |
| Retry | works |
| Camera | works |
| Settings kept | works |

Screenshots of this run:

| # | What it shows | File |
|---|---|---|
| 13 | Postman `GET /api/v1/entries` after adding The Hobbit in the app: one entry, `currentPage` 50, `totalPages` 310, `status` `reading` — 200 OK | [13](postman/13_real_app_create.png) |
| 14 | The same request after editing the progress in the app: `currentPage` 150 — 200 OK | [14](postman/14_real_app_update.png) |
| 15 | The same request after deleting the entry in the app: `[]` — 200 OK | [15](postman/15_real_app_delete.png) |
| 16 | Emulator in airplane mode: Explore shows "Offline: showing saved results. Saved 12 Dec, 11:03." with Retry and the Harry Potter results | [16](postman/16_real_offline_cache.png) |

No screenshot 17 was found in `docs/postman`. No tokens are visible in screenshots 13–16 (MockAPI needs none). Details of each check beyond this list (for example which errors were triggered for Retry) were not reported, so they are not recorded here.

## 2026-12-12 — signed release v1.0.0 (first build), Pixel 7 emulator, Android 14, x86_64

Reported by Bakdaulet Absatarov:

| Check | Result |
|---|---|
| Install the signed APK | installed |
| Sign in | **failed**: "No connection. Check the network and retry." |
| `adb -s emulator-5554 shell dumpsys package com.bakdaulet.booktrack \| Select-String "android.permission.INTERNET"` | no output |

Cause and fix in `docs/release.md` (no INTERNET in the release manifest). The fixed build has not been checked on the emulator or a phone yet.

## 2026-12-12 — fixed release build installed with `adb install -r`, Pixel 7 emulator

Reported by Bakdaulet Absatarov: INTERNET `granted=true`, sign-in works. About: Version 1.0.0 (2), Mode real APIs, Build debug, Environment local, the three hosts correct.

Checked afterwards with adb (22:08): the installed app was a debug build from `flutter run` at 22:03 (debuggable, Android Debug signer, versionCode 2), not the release APK — details in `docs/release.md`. So the sign-in result above was obtained with that debug build. The current release build (22:12) has not been installed or checked on the emulator yet.

## 2026-12-12 — signed release v1.0.0 (22:12 build), Pixel 7 emulator, Android 14, x86_64

Reported by Bakdaulet Absatarov, after uninstalling the debug build and installing the archived x86_64 release APK:

| Check | Result |
|---|---|
| `bash tool/verify_apk.sh --installed emulator-5554` | versionName 1.0.0, versionCode 4002, not debuggable, INTERNET, signed with the BookTrack key, ENV=prod compiled in |
| Sign in (DummyJSON) | works |
| About | 1.0.0 (4002), real APIs, release, prod, the three correct hosts |

Screenshot: [18](postman/18_release_v1.0.0_about.png) — About of the installed release, as listed above; no tokens visible.

Not done: install on a physical Android phone over mobile data (F17).


## 2026-12-15 — checks before v1.1.0, emulator, real mode

Reported by Bakdaulet Absatarov. The device is an Android emulator (screenshots 19–22, same frame as screenshot 18); the build type and the exact build were not reported.

| Check | Result |
|---|---|
| R25: save Reading Progress of The Hobbit at 150 of 310 pages | My Library shows "Saved: The Hobbit — 150 of 310 pages" |
| R27: "Open in Open Library" on Book Details | the browser opens the book's Open Library page |
| R29: sign in, close the app fully, open it again | opens signed in (confirmed by the user; no screenshot) |
| F9: My Library in airplane mode after a load | keeps The Hobbit (Reading · 150 / 310 pages), shows "Showing the last loaded list. No connection. Check the network and retry." with Retry |
| F9: network back, Retry | the banner is gone; the book and its progress are kept |

Screenshots:

| # | What it shows | File |
|---|---|---|
| 19 | My Library with the SnackBar "Saved: The Hobbit — 150 of 310 pages" | [19](postman/19_r25_saved_progress.png) |
| 20 | Browser at `openlibrary.org/works/OL27482…` (address cut off in the bar), The Hobbit page | [20](postman/20_r27_external_link.png) |
| 21 | Airplane mode: My Library with the offline banner, Retry and The Hobbit | [21](postman/21_f9_library_offline.png) |
| 22 | After Retry online: My Library without the banner, The Hobbit at 150 / 310 pages | [22](postman/22_f9_library_retry.png) |

No tokens or personal data are visible in screenshots 19–22. Seen in screenshot 21: the "Retry" text in the offline banner has low contrast (dark red on teal); not changed in this step.

Still not done: install on a physical Android phone over mobile data (F17, R43, box 13 of the release checklist).

## 2026-12-15 — release v1.1.0 (archived x86_64 APK), Android emulator

Reported by Bakdaulet Absatarov:

| Check | Result |
|---|---|
| Install `release_archive/v1.1.0/apk/booktrack-v1.1.0-x86_64-release.apk` | installed |
| `bash tool/verify_apk.sh --installed emulator-5554` | all five checks ok (not debuggable, INTERNET, CAMERA, BookTrack key, ENV=prod) |
| About | 1.1.0 (4003), real APIs, release, prod, the three correct hosts |
| Sign in (DummyJSON) | works |
| Retry on the offline banner | readable (checked by eye) |
| My Library in airplane mode | keeps The Hobbit and its progress, banner with Retry |

Screenshots:

| # | What it shows | File |
|---|---|---|
| 23 | About of the installed release: Version 1.1.0 (4003), Mode real APIs, Build release, Environment prod, hosts openlibrary.org, the MockAPI project, dummyjson.com | [23](postman/23_release_v1.1.0_about.png) |
| 24 | Airplane mode, light theme: My Library keeps The Hobbit (Reading · 150 / 310 pages); the banner's "Retry" is light text on teal, readable | [24](postman/24_release_v1.1.0_offline_retry.png) |

No tokens visible. The dark theme is covered by the contrast test only; no dark-theme screenshot. Not done: install on a physical Android phone over mobile data.
