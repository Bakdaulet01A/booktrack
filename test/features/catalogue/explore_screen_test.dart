import 'package:booktrack/core/api/api_exception.dart';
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
  });
}
