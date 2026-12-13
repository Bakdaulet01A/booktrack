import 'package:flutter/material.dart';
import 'package:booktrack/core/api/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

import 'package:booktrack/features/library/library_entry.dart';
import 'package:booktrack/features/library/progress_navigation.dart';

void main() {
  Future<void> openHobbit(WidgetTester tester) async {
    await openTab(tester, 'My Library');
    await tester.tap(find.text('The Hobbit'));
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('a page above the total shows the message under the field', (
    tester,
  ) async {
    await pumpBookTrack(tester);
    await openHobbit(tester);

    await tester.enterText(field('Current page'), '400');
    await tester.pump();

    expect(find.text('At most 310 pages'), findsOneWidget);
  }, tags: 'exam');

  testWidgets('save updates the library and goes back', (tester) async {
    final deps = await pumpBookTrack(tester);
    await openHobbit(tester);

    await tester.enterText(field('Current page'), '200');
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Reading progress'), findsNothing);
    expect(find.textContaining('200 / 310 pages'), findsOneWidget);
    final saved = await deps.entries.fetchAll();
    expect(saved.first.currentPage, 200);
  });

  testWidgets('leaving with unsaved changes asks first', (tester) async {
    await pumpBookTrack(tester);
    await openHobbit(tester);

    await tester.ensureVisible(field('Notes'));
    await tester.enterText(field('Notes'), 'Halfway');
    await tester.pump(); // the frame that makes the form dirty
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Reading progress'), findsNothing);
  });

  group('R25: the caller uses the returned entry', () {
    testWidgets('My Library confirms what was saved', (tester) async {
      await pumpBookTrack(tester);
      await openHobbit(tester);

      await tester.enterText(field('Current page'), '150');
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Saved: The Hobbit — 150 of 310 pages'), findsOneWidget);
    });

    testWidgets('Back without changes returns nothing: no message', (
      tester,
    ) async {
      await pumpBookTrack(tester);
      await openHobbit(tester);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Reading progress'), findsNothing);
      expect(find.textContaining('Saved:'), findsNothing);
    });

    testWidgets('discarding edits returns nothing: no message', (tester) async {
      await pumpBookTrack(tester);
      await openHobbit(tester);
      await tester.enterText(field('Current page'), '99');
      await tester.pump();

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Saved:'), findsNothing);
    });

    testWidgets('a failed save stays on the screen and returns nothing', (
      tester,
    ) async {
      final deps = await pumpBookTrack(tester);
      await openHobbit(tester);
      deps.entries.failWith = const NoConnectionException();

      await tester.enterText(field('Current page'), '120');
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Reading progress'), findsOneWidget);
      expect(find.textContaining('Saved:'), findsNothing);
    });
  });

  group('savedMessage', () {
    final hobbit = LibraryEntry(
      id: '2',
      workKey: '/works/OL893415W',
      title: 'The Hobbit',
      status: ReadingStatus.reading,
      currentPage: 150,
      totalPages: 310,
      updatedAt: DateTime(2026, 12, 13),
    );

    test('pages of the total', () {
      expect(savedMessage(hobbit), 'Saved: The Hobbit — 150 of 310 pages');
    });

    test('no total known', () {
      expect(
        savedMessage(
          LibraryEntry(
            id: '3',
            workKey: '/works/x',
            title: 'The Hobbit',
            currentPage: 150,
            updatedAt: DateTime(2026, 12, 13),
          ),
        ),
        'Saved: The Hobbit — 150 pages',
      );
    });

    test('finished', () {
      expect(
        savedMessage(hobbit.copyWith(status: ReadingStatus.finished)),
        'Saved: The Hobbit — finished',
      );
    });
  });
}
