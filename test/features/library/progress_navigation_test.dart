import 'package:booktrack/features/library/library_entry.dart';
import 'package:booktrack/features/library/progress_navigation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
}
