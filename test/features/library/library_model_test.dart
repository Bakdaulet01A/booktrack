import 'package:booktrack/core/api/api_exception.dart';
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
    expect(model.isLoading, isFalse);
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
  });
}
