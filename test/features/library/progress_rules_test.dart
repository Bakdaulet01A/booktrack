import 'package:booktrack/features/library/library_entry.dart';
import 'package:booktrack/features/library/progress_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('currentPageError depends on the total and the status', () {
    String? check(String current, String total, ReadingStatus status) =>
        ProgressRules.currentPageError(
          current,
          totalText: total,
          status: status,
        );

    test('required and not negative', () {
      expect(check('', '', ReadingStatus.reading), 'Enter the page you are on');
      expect(check('-1', '', ReadingStatus.reading), 'Cannot be negative');
    }, tags: 'exam');

    test('not above the total, whichever field was typed first', () {
      expect(check('400', '310', ReadingStatus.reading), 'At most 310 pages');
      expect(check('310', '400', ReadingStatus.reading), isNull);
    }, tags: 'exam');

    test('a finished book has every page read', () {
      expect(
        check('100', '310', ReadingStatus.finished),
        'A finished book has all 310 pages read',
      );
      expect(check('310', '310', ReadingStatus.finished), isNull);
      expect(check('5', '', ReadingStatus.finished), isNull);
    }, tags: 'exam');
  });

  test('total pages: optional, whole, in range', () {
    expect(ProgressRules.totalPagesError(''), isNull);
    expect(ProgressRules.totalPagesError('abc'), 'Enter a whole number');
    expect(ProgressRules.totalPagesError('0'), 'From 1 to 20000');
  }, tags: 'exam');

  test('a rating needs a started book', () {
    expect(
      ProgressRules.ratingError(4, ReadingStatus.want),
      'Rate a book after you start it',
    );
    expect(ProgressRules.ratingError(4, ReadingStatus.reading), isNull);
    expect(ProgressRules.ratingError(null, ReadingStatus.want), isNull);
  }, tags: 'exam');

  test('a rating is from 1 to 5 stars', () {
    const outside = 'From 1 to 5 stars';
    expect(ProgressRules.ratingError(0, ReadingStatus.reading), outside);
    expect(ProgressRules.ratingError(6, ReadingStatus.finished), outside);
    expect(ProgressRules.ratingError(1, ReadingStatus.reading), isNull);
    expect(ProgressRules.ratingError(5, ReadingStatus.finished), isNull);
  }, tags: 'exam');

  test('notes are limited to 500 characters', () {
    expect(ProgressRules.notesError('a' * 500), isNull);
    expect(ProgressRules.notesError('a' * 501), 'At most 500 characters');
  }, tags: 'exam');

  test('apply sets the start and finish dates once', () {
    const entry = LibraryEntry(id: '1', workKey: '/works/OL1W', title: 'X');
    final today = DateTime(2026, 12, 12, 15, 30);

    final reading = ProgressRules.apply(
      entry,
      status: ReadingStatus.reading,
      currentPage: 10,
      totalPages: 100,
      rating: null,
      notes: '  ',
      today: today,
    );
    final finished = ProgressRules.apply(
      reading,
      status: ReadingStatus.finished,
      currentPage: 100,
      totalPages: 100,
      rating: 5,
      notes: 'Great',
      today: DateTime(2026, 12, 20),
    );

    expect(reading.startedAt, DateTime(2026, 12, 12));
    expect(reading.notes, isNull);
    expect(finished.startedAt, DateTime(2026, 12, 12));
    expect(finished.finishedAt, DateTime(2026, 12, 20));
    expect(finished.rating, 5);
  }, tags: 'exam');
}
