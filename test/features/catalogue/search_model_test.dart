import 'dart:async';

import 'package:booktrack/core/api/api_exception.dart';
import 'package:booktrack/core/list_status.dart';
import 'package:booktrack/features/catalogue/book.dart';
import 'package:booktrack/features/catalogue/fake_book_repository.dart';
import 'package:booktrack/features/catalogue/search_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeBookRepository repository;
  late SearchModel model;

  setUp(() {
    repository = FakeBookRepository();
    model = SearchModel(repository, debounce: Duration.zero);
  });

  tearDown(() => model.dispose());

  test('starts empty and does not call the API for a blank query', () async {
    await model.search('   ');

    expect(model.status, ListStatus.empty);
    expect(repository.searchCalls, 0);
  });

  test('a query with results gives the data state', () async {
    await model.search('hobbit');

    expect(model.status, ListStatus.data);
    expect(model.books.single.title, 'The Hobbit');
  });

  test('a query without results gives the empty state', () async {
    await model.search('zzzz');

    expect(model.status, ListStatus.empty);
    expect(model.query, 'zzzz');
  });

  test('an error gives the error state and Retry recovers', () async {
    repository.failWith = const ServerException(503);
    await model.search('hobbit');
    expect(model.status, ListStatus.error);
    expect(model.error, isA<ServerException>());

    repository.failWith = null;
    await model.retry();

    expect(model.status, ListStatus.data);
  });

  test('loadMore asks the server for the next page and appends', () async {
    await model.search('practice');
    expect(model.books, hasLength(20));
    expect(model.hasMore, isTrue);

    await model.loadMore();

    expect(model.books, hasLength(30));
    expect(model.hasMore, isFalse);
  });

  test('debounce: only the last text within the window is searched', () async {
    final slow = SearchModel(
      repository,
      debounce: const Duration(milliseconds: 50),
    );
    addTearDown(slow.dispose);

    slow
      ..onQueryChanged('h')
      ..onQueryChanged('ho')
      ..onQueryChanged('hobbit');
    await Future<void>.delayed(const Duration(milliseconds: 120));

    expect(repository.searchCalls, 1);
    expect(slow.query, 'hobbit');
  });

  test('a late answer to an older query is dropped', () async {
    final slow = _OrderedRepository();
    final racing = SearchModel(slow, debounce: Duration.zero);
    addTearDown(racing.dispose);

    final first = racing.search('dune');
    final second = racing.search('hobbit');
    // The newer query answers first, the older one last.
    slow.release('hobbit');
    await second;
    slow.release('dune');
    await first;

    expect(racing.query, 'hobbit');
    expect(racing.books.single.title, 'The Hobbit');
  }, tags: 'exam');
}

/// Answers each query only when the test releases it.
class _OrderedRepository extends FakeBookRepository {
  final _gates = <String, Completer<void>>{};

  void release(String query) => _gates[query]!.complete();

  @override
  Future<BookPage> search(String query, {int page = 1, int limit = 20}) async {
    await (_gates[query] = Completer<void>()).future;
    return super.search(query, page: page, limit: limit);
  }
}
