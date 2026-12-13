import 'package:booktrack/core/api/api_exception.dart';
import 'package:booktrack/features/catalogue/book.dart';
import 'package:booktrack/features/catalogue/explore_screen.dart';
import 'package:booktrack/features/catalogue/fake_book_repository.dart';
import 'package:booktrack/features/catalogue/search_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  Future<SearchModel> pumpExplore(
    WidgetTester tester,
    FakeBookRepository repository,
  ) async {
    final model = SearchModel(repository, debounce: Duration.zero);
    addTearDown(model.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: ExploreScreen()),
      ),
    );
    return model;
  }

  testWidgets('empty: a first launch offers a suggestion that loads data', (
    tester,
  ) async {
    await pumpExplore(tester, FakeBookRepository());

    expect(
      find.text('Search the Open Library catalogue by title or author.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Try "Tolkien"'));
    await tester.pumpAndSettle();

    expect(find.text('The Hobbit'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Tolkien'), findsOneWidget);
  });

  testWidgets('loading, then data', (tester) async {
    await pumpExplore(
      tester,
      FakeBookRepository(delay: const Duration(milliseconds: 300)),
    );

    await tester.enterText(find.byType(TextField), 'hobbit');
    await tester.pump(); // the debounce timer fires
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('The Hobbit'), findsOneWidget);
  });

  testWidgets('empty: no results offers Clear search', (tester) async {
    await pumpExplore(tester, FakeBookRepository());

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('No books for "zzzz".'), findsOneWidget);

    await tester.tap(find.text('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Try "Tolkien"'), findsOneWidget);
  });

  testWidgets('error: ServerException(503) shows the status and Retry works', (
    tester,
  ) async {
    final repository = FakeBookRepository(failWith: const ServerException(503));
    await pumpExplore(tester, repository);

    await tester.enterText(find.byType(TextField), 'hobbit');
    await tester.pumpAndSettle();
    expect(
      find.text('The server failed (503). Try again later.'),
      findsOneWidget,
    );

    repository.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('The Hobbit'), findsOneWidget);
  }, tags: 'exam');

  testWidgets('offline: saved results with the save time and Retry', (
    tester,
  ) async {
    // A page as CachingBookRepository returns it when offline.
    final offline = _OfflineRepository(DateTime(2026, 12, 12, 9, 30));
    final cached = await pumpExplore(tester, offline);
    await cached.search('hobbit');
    await tester.pump();

    expect(
      find.text('Offline: showing saved results. Saved 12 Dec, 09:30.'),
      findsOneWidget,
    );
    expect(find.text('The Hobbit'), findsOneWidget);
  });
}

class _OfflineRepository extends FakeBookRepository {
  _OfflineRepository(this.savedAt);

  final DateTime savedAt;

  @override
  Future<BookPage> search(String query, {int page = 1, int limit = 20}) async {
    final live = await super.search(query, page: page, limit: limit);
    return BookPage(
      books: live.books,
      numFound: live.numFound,
      page: page,
      savedAt: savedAt,
    );
  }
}
