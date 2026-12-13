import 'package:booktrack/core/api/api_exception.dart';
import 'package:booktrack/core/list_status.dart';
import 'package:booktrack/features/library/fake_entry_repository.dart';
import 'package:booktrack/features/library/library_entry.dart';
import 'package:booktrack/features/library/library_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('load fills the list from the repository', () async {
    final model = LibraryModel(FakeEntryRepository());

    await model.load();

    expect(model.entries, hasLength(3));
    expect(model.readingCount, 1);
    expect(model.error, isNull);
  });

  test('load failure keeps the error for the screen', () async {
    final model = LibraryModel(
      FakeEntryRepository(failWith: const NoConnectionException()),
    );

    await model.load();

    expect(model.entries, isEmpty);
    expect(model.error, isA<NoConnectionException>());
    expect(model.status, ListStatus.error);
  });

  test('add uses the entry the server returned, with its id', () async {
    final model = LibraryModel(FakeEntryRepository(seed: const []));

    final error = await model.add(
      const LibraryEntry(id: '', workKey: '/works/OL1W', title: 'New'),
    );

    expect(error, isNull);
    expect(model.entries.single.id, isNotEmpty);
  });

  test('a failed delete keeps the entry in the list', () async {
    final repository = FakeEntryRepository();
    final model = LibraryModel(repository);
    await model.load();

    repository.failWith = const ServerException(500);
    final error = await model.remove('1');

    expect(error, isA<ServerException>());
    expect(model.entries.map((e) => e.id), contains('1'));
  }, tags: 'exam');

  test('the filter shows one status without changing the list', () async {
    final model = LibraryModel(FakeEntryRepository());
    await model.load();

    model.setFilter(ReadingStatus.finished);

    expect(model.visibleEntries.single.title, 'Fantastic Mr Fox');
    expect(model.entries, hasLength(3));
  });

  test('a filter with no books is the empty state', () async {
    final model = LibraryModel(
      FakeEntryRepository(seed: FakeEntryRepository.defaultSeed.sublist(0, 1)),
    );
    await model.load();

    model.setFilter(ReadingStatus.finished);

    expect(model.status, ListStatus.empty);
  });

  test('update replaces the entry with the server answer', () async {
    final model = LibraryModel(FakeEntryRepository());
    await model.load();

    final error = await model.update(
      model.entries.first.copyWith(currentPage: 200),
    );

    expect(error, isNull);
    expect(model.entries.first.currentPage, 200);
  });

  test('a second save while one is in flight is refused', () async {
    final model = LibraryModel(
      FakeEntryRepository(delay: const Duration(milliseconds: 20)),
    );
    await model.load();

    final first = model.remove('1');
    final second = await model.remove('2');

    expect(second, LibraryModel.busy);
    expect(await first, isNull);
    expect(model.entries.map((e) => e.id), ['2', '3']);
  }, tags: 'exam');
}
