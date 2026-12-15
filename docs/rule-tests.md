# Rule tests turn red when the rule is broken (R36)

Run 2026-12-13 with `python -I tool/rule_mutations.py`: each rule below was broken on its own in the working copy, the whole suite ran (`flutter test`), the failing tests were recorded, and the file was restored byte for byte. Nothing broken was committed.

- Baseline before: `00:20 +150: All tests passed!`
- After restoring: `00:11 +150: All tests passed!`; working tree unchanged: **yes**
- Rules caught: **17 of 17**

| # | Rule | Broken in | Tests that turned red |
|---|---|---|---|
| 1 | Current page is at most the total pages | `lib/features/library/progress_rules.dart` | `a page above the total shows the message under the field`<br>`currentPageError depends on the total and the status not above the total, whichever field was typed first` |
| 2 | Current page cannot be negative | `lib/features/library/progress_rules.dart` | `currentPageError depends on the total and the status required and not negative` |
| 3 | A finished book has all pages read (validation) | `lib/features/library/progress_rules.dart` | `currentPageError depends on the total and the status a finished book has every page read` |
| 4 | Total pages from 1 to 20000 | `lib/features/library/progress_rules.dart` | `total pages: optional, whole, in range` |
| 5 | Rating from 1 to 5 stars | `lib/features/library/progress_rules.dart` | `a rating is from 1 to 5 stars` |
| 6 | A rating needs a started book | `lib/features/library/progress_rules.dart` | `a rating needs a started book` |
| 7 | Notes at most 500 characters | `lib/features/library/progress_rules.dart` | `notes are limited to 500 characters` |
| 8 | Start date is kept once set | `lib/features/library/progress_rules.dart` | `apply sets the start and finish dates once` |
| 9 | Unknown status from the server falls back to Want | `lib/features/library/library_entry.dart` | `the generated seed row does not break the list` |
| 10 | One save at a time | `lib/features/library/library_model.dart` | `a second save while one is in flight is refused` |
| 11 | A failed delete keeps the entry | `lib/features/library/library_model.dart` | `a failed delete keeps the entry in the list` |
| 12 | A stale search answer is dropped | `lib/features/catalogue/search_model.dart` | `a late answer to an older query is dropped` |
| 13 | An answer after dispose() is dropped | `lib/features/catalogue/book_details_model.dart` | `BookDetailsModel: details after dispose are dropped`<br>`leaving Book Details while it loads: no error later` |
| 14 | Offline: saved catalogue page; other errors are not hidden | `lib/features/catalogue/caching_book_repository.dart` | `a server error is not hidden by the cache` |
| 15 | A 401 sends the user to login | `lib/core/api/api_client.dart` | `401 calls onUnauthorized, then throws`<br>`F3: a 401 from /auth/me clears the token and opens login`<br>`me sends the stored token; 401 expires the session` |
| 16 | Wrong JSON types become BadResponseException | `lib/core/api/parse.dart` | `a TypeError (wrong JSON type in a cast) becomes BadResponseException` |
| 17 | Release manifest declares INTERNET | `android/app/src/main/AndroidManifest.xml` | `main manifest declares INTERNET` |

Not mutated here: rules enforced only by layout or platform behaviour (adaptive breakpoints, permission dialogs) and the layer rules, which `tool/check_layers.sh` checks.
## Gaps the first runs found (2026-12-13), fixed before this run

- *Rating from 1 to 5 stars*: no test turned red → added `a rating is from 1 to 5 stars`.
- *A stale search answer is dropped*: the old test let both answers arrive in order, so it passed even without the check → the test now releases the newer answer first and the older one last.
- *Wrong JSON types*: the `TypeError` branch of `parseBody` was never reached (the JSON reader throws `FormatException`) → added a `parseBody` test (now in `test/core/api/api_client_test.dart`).
