import 'package:booktrack/core/api/api_exception.dart';
import 'package:booktrack/features/library/fake_entry_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('data: lists the books; the filter shows one shelf', (
    tester,
  ) async {
    await pumpBookTrack(tester);
    await openTab(tester, 'My Library');

    expect(find.text('The Hobbit'), findsOneWidget);
    expect(find.text('Children of Dune'), findsOneWidget);

    final finished = find.widgetWithText(ChoiceChip, 'Finished');
    await tester.ensureVisible(finished);
    await tester.pumpAndSettle();
    await tester.tap(finished);
    await tester.pumpAndSettle();

    expect(find.text('Fantastic Mr Fox'), findsOneWidget);
    expect(find.text('The Hobbit'), findsNothing);
  }, tags: 'exam');

  testWidgets('delete asks first; Cancel keeps, Remove deletes', (
    tester,
  ) async {
    await pumpBookTrack(tester);
    await openTab(tester, 'My Library');

    await tester.tap(find.byTooltip('Remove').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('The Hobbit'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();
    expect(find.text('The Hobbit'), findsNothing);
    expect(find.text('Removed from My Library'), findsOneWidget);
  });

  testWidgets('empty: an empty library sends the user to Explore', (
    tester,
  ) async {
    await pumpBookTrack(
      tester,
      deps: TestDeps(entries: FakeEntryRepository(seed: const [])),
    );
    await openTab(tester, 'My Library');

    expect(
      find.text('Your library is empty. Find a book to start.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Explore books'));
    await tester.pumpAndSettle();
    expect(find.text('Try "Tolkien"'), findsOneWidget);
  });

  testWidgets('loading, then error with Retry that recovers', (tester) async {
    final entries = FakeEntryRepository(
      failWith: const ServerException(503),
      delay: const Duration(milliseconds: 100),
    );
    final deps = TestDeps(entries: entries);
    await pumpBookTrack(tester, deps: deps);
    await openTab(tester, 'My Library');
    expect(
      find.text('The server failed (503). Try again later.'),
      findsOneWidget,
    );

    entries.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('The Hobbit'), findsOneWidget);
  });

  testWidgets('from 600 px two columns, and the largest font fits', (
    tester,
  ) async {
    await pumpBookTrack(tester, size: const Size(900, 700), textScale: 2);
    await tester.tap(find.text('My Library').first);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    final hobbit = tester.getTopLeft(find.text('The Hobbit'));
    final fox = tester.getTopLeft(find.text('Fantastic Mr Fox'));
    expect(fox.dy, hobbit.dy, reason: 'two books side by side');
    expect(tester.takeException(), isNull);
  });

  testWidgets('offline reload keeps the last list with the error and Retry', (
    tester,
  ) async {
    final deps = await pumpBookTrack(tester);
    await openTab(tester, 'My Library');

    deps.entries.failWith = const NoConnectionException();
    await tester.fling(find.text('The Hobbit'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Showing the last loaded list.'),
      findsOneWidget,
    );
    expect(find.text('The Hobbit'), findsOneWidget);

    deps.entries.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Showing the last loaded list.'), findsNothing);
  });
}
