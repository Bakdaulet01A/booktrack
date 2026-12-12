import 'package:booktrack/core/api/api_exception.dart';
import 'package:booktrack/core/list_status.dart';
import 'package:booktrack/features/catalogue/fake_book_repository.dart';
import 'package:booktrack/features/library/fake_entry_repository.dart';
import 'package:booktrack/features/library/library_entry.dart';
import 'package:booktrack/features/library/stats_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DateTime clock() => DateTime(2026, 11, 25);

  test('loads entries and catalogue books into statistics', () async {
    final model = StatsModel(
      FakeEntryRepository(),
      FakeBookRepository(),
      clock: clock,
    );

    await model.load();

    expect(model.status, ListStatus.data);
    expect(model.stats?.total, 3);
    expect(model.stats?.finishedThisMonth, 1);
    expect(model.stats?.topSubjects, isNotEmpty);
  });

  test('a book missing from the catalogue does not fail the screen', () async {
    final model = StatsModel(
      FakeEntryRepository(
        seed: const [
          LibraryEntry(id: '9', workKey: '/works/GONE', title: 'Gone'),
        ],
      ),
      FakeBookRepository(),
      clock: clock,
    );

    await model.load();

    expect(model.status, ListStatus.data);
    expect(model.missingBooks, 1);
  });

  test(
    'a library failure is the error state; empty library is empty',
    () async {
      final failing = StatsModel(
        FakeEntryRepository(failWith: const ServerException(500)),
        FakeBookRepository(),
      );
      await failing.load();
      expect(failing.status, ListStatus.error);

      final empty = StatsModel(
        FakeEntryRepository(seed: const []),
        FakeBookRepository(),
      );
      await empty.load();
      expect(empty.status, ListStatus.empty);
    },
  );
}
