import 'package:booktrack/core/api/api_exception.dart';
import 'package:booktrack/core/list_status.dart';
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
    final delayed = FakeBookRepository(delay: const Duration(milliseconds: 30));
    final racing = SearchModel(delayed, debounce: Duration.zero);
    addTearDown(racing.dispose);

    final first = racing.search('dune');
    final second = racing.search('hobbit');
    await Future.wait([first, second]);

    expect(racing.query, 'hobbit');
    expect(racing.books.single.title, 'The Hobbit');
  });
}
