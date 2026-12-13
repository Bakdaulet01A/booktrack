import 'package:booktrack/features/library/fake_entry_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  Future<void> openFromSearch(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField), query);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tester.tap(find.text('The Hobbit'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'details show the description; Add puts the book in the library',
    (tester) async {
      final deps = TestDeps(entries: FakeEntryRepository(seed: const []));
      await pumpBookTrack(tester, deps: deps);
      await openFromSearch(tester, 'hobbit');

      expect(
        find.text('Bilbo Baggins goes there and back again.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Add to library'));
      await tester.pumpAndSettle();

      expect(find.text('Added to My Library'), findsOneWidget);
      expect(find.text('In your library · Update progress'), findsOneWidget);
      expect((await deps.entries.fetchAll()).single.totalPages, 310);
    },
  );

  testWidgets('from 600 px the cover sits beside the text', (tester) async {
    await pumpBookTrack(tester, size: const Size(900, 700));
    await openFromSearch(tester, 'hobbit');

    final cover = tester.getTopLeft(
      find.text('Bilbo Baggins goes there and back again.'),
    );
    expect(cover.dx, greaterThan(200));
  });

  group('R27: Open in Open Library', () {
    testWidgets('opens the work page of the book', (tester) async {
      final deps = await pumpBookTrack(tester);
      await openFromSearch(tester, 'hobbit');

      await tester.ensureVisible(find.text('Open in Open Library'));
      await tester.tap(find.text('Open in Open Library'));
      await tester.pumpAndSettle();

      expect(deps.links.opened, [
        Uri.parse('https://openlibrary.org/works/OL893415W'),
      ]);
      expect(find.textContaining('Could not open'), findsNothing);
    });

    testWidgets('no browser: a message with the link', (tester) async {
      final deps = TestDeps()..links.succeeds = false;
      await pumpBookTrack(tester, deps: deps);
      await openFromSearch(tester, 'hobbit');

      await tester.ensureVisible(find.text('Open in Open Library'));
      await tester.tap(find.text('Open in Open Library'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Could not open the browser. '
          'Link: https://openlibrary.org/works/OL893415W',
        ),
        findsOneWidget,
      );
    });
  });
}
