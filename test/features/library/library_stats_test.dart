import 'package:booktrack/features/catalogue/book.dart';
import 'package:booktrack/features/library/library_entry.dart';
import 'package:booktrack/features/library/library_stats.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 12);
  final entries = [
    const LibraryEntry(
      id: '1',
      workKey: '/works/A',
      title: 'A',
      status: ReadingStatus.reading,
      currentPage: 50,
      // no totalPages: the catalogue page count is used
    ),
    LibraryEntry(
      id: '2',
      workKey: '/works/B',
      title: 'B',
      status: ReadingStatus.finished,
      currentPage: 200,
      totalPages: 200,
      finishedAt: DateTime(2026, 12, 3),
    ),
    LibraryEntry(
      id: '3',
      workKey: '/works/C',
      title: 'C',
      status: ReadingStatus.finished,
      currentPage: 90,
      totalPages: 90,
      finishedAt: DateTime(2026, 10, 1),
    ),
  ];
  const books = {
    '/works/A': Book(
      workKey: '/works/A',
      title: 'A',
      pageCount: 100,
      subjects: ['Fantasy', 'Dragons'],
    ),
    '/works/B': Book(workKey: '/works/B', title: 'B', subjects: ['Fantasy']),
  };

  test('F5: joins entries with catalogue books', () {
    final stats = LibraryStats.compute(entries, books, now: now);

    expect(stats.pagesPlanned, 100 + 200 + 90, reason: 'A from the catalogue');
    expect(stats.averageProgress, 0.5, reason: '50 of the catalogue 100');
    expect(stats.topSubjects.first, (subject: 'Fantasy', count: 2));
    expect(stats.topSubjects, hasLength(2), reason: 'C has no catalogue book');
  });

  test('counts, pages read and finished this month', () {
    final stats = LibraryStats.compute(entries, books, now: now);

    expect(stats.total, 3);
    expect(stats.byStatus[ReadingStatus.finished], 2);
    expect(stats.byStatus[ReadingStatus.want], 0);
    expect(stats.pagesRead, 340);
    expect(stats.finishedThisMonth, 1);
  });

  test('an empty library gives zeros', () {
    final stats = LibraryStats.compute(const [], const {}, now: now);

    expect(stats.total, 0);
    expect(stats.averageProgress, 0);
    expect(stats.topSubjects, isEmpty);
  });
}
