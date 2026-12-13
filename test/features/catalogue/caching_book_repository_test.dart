import 'dart:io';

import 'package:booktrack/core/api/api_exception.dart';
import 'package:booktrack/core/storage/file_cache.dart';
import 'package:booktrack/features/catalogue/caching_book_repository.dart';
import 'package:booktrack/features/catalogue/fake_book_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  late FakeBookRepository network;
  late CachingBookRepository repository;
  final savedAt = DateTime(2026, 12, 12, 9, 30);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('booktrack_catalogue');
    network = FakeBookRepository();
    repository = CachingBookRepository(
      network,
      FileCache(() async => directory, clock: () => savedAt),
    );
  });

  tearDown(() => directory.delete(recursive: true));

  test('online: live results, no save time', () async {
    final page = await repository.search('hobbit');

    expect(page.books.single.title, 'The Hobbit');
    expect(page.savedAt, isNull);
  });

  test('offline: the saved page with its save time', () async {
    await repository.search('hobbit');
    network.failWith = const NoConnectionException();

    final page = await repository.search('hobbit');

    expect(page.books.single.title, 'The Hobbit');
    expect(page.savedAt, savedAt);
  });

  test('offline without a saved page is still NoConnectionException', () {
    network.failWith = const NoConnectionException();

    expect(repository.search('dune'), throwsA(isA<NoConnectionException>()));
  });

  test('a server error is not hidden by the cache', () async {
    await repository.search('hobbit');
    network.failWith = const ServerException(503);

    expect(repository.search('hobbit'), throwsA(isA<ServerException>()));
  }, tags: 'exam');

  test('details come from the cache when offline', () async {
    await repository.details('/works/OL893415W');
    network.failWith = const NoConnectionException();

    final book = await repository.details('/works/OL893415W');

    expect(book.title, 'The Hobbit');
  });
}
