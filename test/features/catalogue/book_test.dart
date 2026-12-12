import 'package:booktrack/features/catalogue/book.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Book.fromSearchJson', () {
    test('reads a search document as Open Library sends it', () {
      final book = Book.fromSearchJson({
        'author_name': ['Frank Herbert'],
        'cover_i': 6976407,
        'first_publish_year': 1976,
        'key': '/works/OL893516W',
        'number_of_pages_median': 504,
        'title': 'Children of Dune',
      });

      expect(book.workKey, '/works/OL893516W');
      expect(book.authors, ['Frank Herbert']);
      expect(book.coverId, 6976407);
      expect(book.firstPublishYear, 1976);
      expect(book.pageCount, 504);
    });

    test('missing optional fields read as null or empty', () {
      final book = Book.fromSearchJson({'key': '/works/OL1W', 'title': 'X'});

      expect(book.authors, isEmpty);
      expect(book.authorsLabel, 'Unknown author');
      expect(book.coverId, isNull);
      expect(book.firstPublishYear, isNull);
    });

    test('a wrong type names the field', () {
      expect(
        () => Book.fromSearchJson({'key': '/works/OL1W', 'title': 42}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'field '
                '"title" expected String, got int',
          ),
        ),
      );
    });
  });

  group('Book.fromWorkJson', () {
    test('description as a plain string', () {
      final book = Book.fromWorkJson({
        'key': '/works/OL45804W',
        'title': 'Fantastic Mr Fox',
        'description': 'A fox outwits three farmers.',
        'covers': [6498519],
        'subjects': ['Foxes', 'Farmers'],
      });

      expect(book.description, 'A fox outwits three farmers.');
      expect(book.coverId, 6498519);
      expect(book.subjects, ['Foxes', 'Farmers']);
    });

    test('description as a {type, value} object', () {
      final book = Book.fromWorkJson({
        'key': '/works/OL45804W',
        'title': 'Fantastic Mr Fox',
        'description': {'type': '/type/text', 'value': 'From the object.'},
        'covers': [-1],
      });

      expect(book.description, 'From the object.');
      expect(book.coverId, isNull, reason: '-1 means no cover');
    });
  });

  test('toJson and fromJson round-trip', () {
    const book = Book(
      workKey: '/works/OL1W',
      title: 'The Hobbit',
      authors: ['J. R. R. Tolkien'],
      coverId: 1,
      firstPublishYear: 1937,
      pageCount: 310,
      description: 'There and back again.',
      subjects: ['Fantasy'],
    );

    final copy = Book.fromJson(book.toJson());

    expect(copy.toJson(), book.toJson());
  });
}
