import 'package:booktrack/features/library/library_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The body MockAPI returned for POST /entries (docs/api-tests.md, #2).
  final created = <String, dynamic>{
    'workKey': '/works/OL893415W',
    'title': 'The Hobbit',
    'author': 'J. R. R. Tolkien',
    'coverId': 0,
    'status': 'reading',
    'currentPage': 50,
    'totalPages': 310,
    'rating': 5,
    'notes': 'Test book',
    'startedAt': '2026-12-11',
    'finishedAt': null,
    'updatedAt': '2026-12-11',
    'id': '2',
  };

  test('reads the entry MockAPI returned', () {
    final entry = LibraryEntry.fromJson(created);

    expect(entry.id, '2');
    expect(entry.status, ReadingStatus.reading);
    expect(entry.coverId, isNull, reason: 'coverId 0 means no cover');
    expect(entry.startedAt, DateTime(2026, 12, 11));
    expect(entry.finishedAt, isNull);
  });

  test('the generated seed row does not break the list', () {
    final entry = LibraryEntry.fromJson({
      'workKey': 'workKey 1',
      'title': 'title 1',
      'author': 'author 1',
      'coverId': 8,
      'status': 'status 1',
      'currentPage': 50,
      'totalPages': 90,
      'rating': 87,
      'notes': 'notes 1',
      'startedAt': 'startedAt 1',
      'finishedAt': 'finishedAt 1',
      'updatedAt': 'updatedAt 1',
      'id': '1',
    });

    expect(entry.status, ReadingStatus.want);
    expect(entry.rating, isNull, reason: 'rating is 1-5');
    expect(entry.startedAt, isNull);
  }, tags: 'exam');

  test('progress and pages left are derived from the pages', () {
    final entry = LibraryEntry.fromJson(created);

    expect(entry.progress, closeTo(50 / 310, 1e-9));
    expect(entry.pagesLeft, 260);
    expect(entry.copyWith(currentPage: 400).progress, 1);
    expect(entry.copyWith(currentPage: 400).pagesLeft, 0);
  });

  test('unknown page count gives zero progress', () {
    const entry = LibraryEntry(id: '1', workKey: '/works/OL1W', title: 'X');

    expect(entry.progress, 0);
    expect(entry.pagesLeft, isNull);
  });

  test('toJson round-trips and sends no cover as null', () {
    final entry = LibraryEntry.fromJson(created);
    final json = entry.toJson();

    expect(json['coverId'], isNull);
    expect(json['startedAt'], '2026-12-11');
    expect(json.containsKey('id'), isFalse, reason: 'the server assigns id');
    final copy = LibraryEntry.fromJson({...json, 'id': '2'});
    expect(copy.toJson(), json);
  });

  test('a wrong type names the field', () {
    expect(
      () => LibraryEntry.fromJson({...created, 'currentPage': '50'}),
      throwsA(isA<FormatException>()),
    );
  });
}
