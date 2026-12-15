# Test suites and timing (F12)

F12 asks for at least 15 green tests that run in under 15 s offline, with a widget test for each feature and for the auth gate. The course brief does not say whether the 15 s limit covers the whole test suite or a chosen exam set; the teacher has not clarified this. Both are measured below, separately.

## Exam suite (fast)

Command (Windows PowerShell, from the project folder):

```powershell
flutter test --no-pub --tags exam test/exam_suite.dart
```

- `test/exam_suite.dart` has no tests of its own. It imports 14 existing test files and runs only the tests tagged `exam` (the tag is declared in `dart_test.yaml`), all in one isolate, so the code is compiled once. The file name does not end in `_test.dart`, so a plain `flutter test` does not run these tests a second time.
- 25 tests, all taken from the full suite; none is copied or weakened.
- Widget tests: Explore (catalogue), My Library and Reading Progress (library), Profile, Login (auth), and the auth gate: `auth gate: login stores the token and opens the home tabs`, `auth gate: a stored session opens home; sign out asks`, `F3: a 401 from /auth/me clears the token and opens login`.
- All 17 named rules: `python -I tool/rule_mutations.py --exam` broke each rule once and ran only the exam suite; 17 of 17 turned a test red, and the tree was unchanged afterwards ([rule-tests-exam.md](rule-tests-exam.md)).
- Offline: the suite sets an `HttpOverrides` that throws on any HTTP client; a temporary probe test that opened an `HttpClient` failed with "the exam suite must not use the network", and was then removed. `--no-pub` skips the package download step. The flutter tool itself ran with `HTTP_PROXY`/`HTTPS_PROXY` pointing to a closed local port. The network adapter was not switched off.

Whole command time, `Measure-Command`, 2026-12-14, Windows 11, Intel Core i5-12450H, Flutter 3.47.4, no Gradle or Java process running:

| Run | Wall time | Flutter's own timer |
|---|---|---|
| 1 | 6.1 s | 00:02, 25 passed |
| 2 | 6.4 s | 00:02, 25 passed |
| 3 | 6.3 s | 00:02, 25 passed |

## Full suite

```powershell
flutter test
```

152 tests in 29 files (150 until 2026-12-14; the offline-banner contrast test added two); each file is compiled and started in its own isolate, which is where most of the time goes.

| Date | Runs | Wall time | Flutter's own timer |
|---|---|---|---|
| 2026-12-15 (release check, right after `flutter analyze`, 152 tests) | 1 | not measured | 00:26, 152 passed |
| 2026-12-14 (network blocked as above, `--no-pub`) | 3 | 12.3 s, 12.5 s, 12.6 s | 00:08–00:09, 150 passed |
| 2026-12-13 | 7 | 13.9–17.7 s | 00:08–00:12, 150 passed |

The full suite stays under 15 s only on some runs, so it does not meet the limit reliably.
