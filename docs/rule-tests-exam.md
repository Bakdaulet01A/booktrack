# Rule tests turn red when the rule is broken (R36, exam suite only)

Run 2026-12-14 with `python -I tool/rule_mutations.py --exam`: each rule below was broken on its own in the working copy, `flutter test --no-pub --tags exam test/exam_suite.dart` ran, the failing tests were recorded, and the file was restored byte for byte. Nothing broken was committed.

- Baseline before: `00:02 +25: All tests passed!`
- After restoring: `00:02 +25: All tests passed!`; working tree unchanged: **yes**
- Rules caught: **0 of 17**

| # | Rule | Broken in | Tests that turned red |
|---|---|---|---|
| 1 | Current page is at most the total pages | `lib/features/library/progress_rules.dart` | **none — not caught** |
| 2 | Current page cannot be negative | `lib/features/library/progress_rules.dart` | **none — not caught** |
| 3 | A finished book has all pages read (validation) | `lib/features/library/progress_rules.dart` | **none — not caught** |
| 4 | Total pages from 1 to 20000 | `lib/features/library/progress_rules.dart` | **none — not caught** |
| 5 | Rating from 1 to 5 stars | `lib/features/library/progress_rules.dart` | **none — not caught** |
| 6 | A rating needs a started book | `lib/features/library/progress_rules.dart` | **none — not caught** |
| 7 | Notes at most 500 characters | `lib/features/library/progress_rules.dart` | **none — not caught** |
| 8 | Start date is kept once set | `lib/features/library/progress_rules.dart` | **none — not caught** |
| 9 | Unknown status from the server falls back to Want | `lib/features/library/library_entry.dart` | **none — not caught** |
| 10 | One save at a time | `lib/features/library/library_model.dart` | **none — not caught** |
| 11 | A failed delete keeps the entry | `lib/features/library/library_model.dart` | **none — not caught** |
| 12 | A stale search answer is dropped | `lib/features/catalogue/search_model.dart` | **none — not caught** |
| 13 | An answer after dispose() is dropped | `lib/features/catalogue/book_details_model.dart` | **none — not caught** |
| 14 | Offline: saved catalogue page; other errors are not hidden | `lib/features/catalogue/caching_book_repository.dart` | **none — not caught** |
| 15 | A 401 sends the user to login | `lib/core/api/api_client.dart` | **none — not caught** |
| 16 | Wrong JSON types become BadResponseException | `lib/core/api/parse.dart` | **none — not caught** |
| 17 | Release manifest declares INTERNET | `android/app/src/main/AndroidManifest.xml` | **none — not caught** |

Not mutated here: rules enforced only by layout or platform behaviour (adaptive breakpoints, permission dialogs) and the layer rules, which `tool/check_layers.sh` checks.
