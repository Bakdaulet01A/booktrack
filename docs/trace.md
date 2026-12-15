# Planted crash and its stack trace (R38)

Recorded on 2026-12-15. A defect was planted on purpose, one test was run, and the file was restored with `git checkout` (`git diff --quiet` was clean afterwards); the defect is not in any commit.

## The planted defect

`lib/features/library/library_entry.dart`, line 39, in `LibraryEntry.fromJson`:

```dart
// correct:
id: json.read<String>('id'),
// planted:
id: (json['id'] as int).toString(), // PLANTED
```

MockAPI returns the id as a JSON string (`"id": "2"`, see `docs/api-tests.md`), so the cast to `int` fails.

## The output (real, unedited)

Command: `flutter test --no-pub test/features/library/library_entry_test.dart --plain-name "reads the entry MockAPI returned"`

```
00:00 +0: loading C:/Users/huawei/hello/final_project/test/features/library/library_entry_test.dart
00:00 +0: reads the entry MockAPI returned
00:00 +0 -1: reads the entry MockAPI returned [E]
  type 'String' is not a subtype of type 'int' in type cast
  package:booktrack/features/library/library_entry.dart 39:23  new LibraryEntry.fromJson
  test\features\library\library_entry_test.dart 23:32          main.<fn>
  
00:00 +0 -1: Some tests failed.

Failing tests:
  C:/Users/huawei/hello/final_project/test/features/library/library_entry_test.dart: reads the entry MockAPI returned
```

## Reading it

| Part | Value | Meaning |
|---|---|---|
| Message | `type 'String' is not a subtype of type 'int' in type cast` | a `TypeError`: an `as int` met a `String` |
| First own frame | `package:booktrack/features/library/library_entry.dart 39:23` | our code: line 39, column 23, which is the `as` keyword |
| Function | `new LibraryEntry.fromJson` | the factory that parses one MockAPI entry |
| Caller | `test\features\library\library_entry_test.dart 23:32` | the test that passes the body MockAPI returned for `POST /entries` |
| Path | test → `LibraryEntry.fromJson` → the cast | the crash happens while parsing, before any widget sees the data |

## Why the real code does not crash

`json.read<String>('id')` checks the type. A wrong type throws a `FormatException` naming the field; `parseBody` logs it with `dart:developer` `log()` (name `api`) and turns it into `BadResponseException('entries: …')`, which the UI shows as a message (R14, R15, F10). The test `reads the entry MockAPI returned` is the guard: red with the planted line, green with the real one (`00:00 +1: All tests passed!` after the restore).

## Logging in `lib/`

No `print()` in `lib/`. `ApiClient` logs method, path, status and time with `dart:developer` `log()` in debug builds only and never logs headers (R11). `parseBody` logs the resource and the field of a bad response with `log()`; that call is not wrapped in `kDebugMode`, and it carries no headers or token.
