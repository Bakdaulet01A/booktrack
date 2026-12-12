import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_repository.dart';

/// Deterministic catalogue for tests and `USE_FAKES=true`.
///
/// The queries `offline` and `error` fail on purpose, so the error states
/// can be shown in the demo without breaking the network.
class FakeBookRepository implements BookRepository {
  FakeBookRepository({this.delay = Duration.zero, this.failWith});

  final Duration delay;

  /// When set, every call throws it.
  ApiException? failWith;

  int searchCalls = 0;

  static final List<Book> books = [
    const Book(
      workKey: '/works/OL893415W',
      title: 'The Hobbit',
      authors: ['J. R. R. Tolkien'],
      firstPublishYear: 1937,
      pageCount: 310,
      subjects: ['Fantasy', 'Dragons'],
      description: 'Bilbo Baggins goes there and back again.',
    ),
    const Book(
      workKey: '/works/OL45804W',
      title: 'Fantastic Mr Fox',
      authors: ['Roald Dahl'],
      firstPublishYear: 1970,
      pageCount: 96,
      subjects: ['Foxes', 'Farmers'],
    ),
    const Book(
      workKey: '/works/OL893516W',
      title: 'Children of Dune',
      authors: ['Frank Herbert'],
      firstPublishYear: 1976,
      pageCount: 504,
      subjects: ['Science fiction'],
    ),
    const Book(
      workKey: '/works/OL82563W',
      title: "Harry Potter and the Philosopher's Stone",
      authors: ['J. K. Rowling'],
      firstPublishYear: 1997,
      pageCount: 223,
      subjects: ['Magic', 'Schools'],
    ),
    for (var i = 1; i <= 30; i++)
      Book(
        workKey: '/works/OLFAKE${i}W',
        title: 'Practice Book $i',
        authors: const ['Fake Author'],
        firstPublishYear: 2000 + i,
        pageCount: 100 + i,
      ),
  ];

  @override
  Future<BookPage> search(String query, {int page = 1, int limit = 20}) async {
    searchCalls++;
    await _wait(query);
    final q = query.trim().toLowerCase();
    final found = [
      for (final book in books)
        if (book.title.toLowerCase().contains(q) ||
            book.authors.any((a) => a.toLowerCase().contains(q)))
          book,
    ];
    final start = (page - 1) * limit;
    return BookPage(
      books: found.skip(start).take(limit).toList(),
      numFound: found.length,
      page: page,
    );
  }

  @override
  Future<Book> details(String workKey) async {
    await _wait('');
    for (final book in books) {
      if (book.workKey == workKey) return book;
    }
    throw const NotFoundException();
  }

  Future<void> _wait(String query) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final failure = failWith;
    if (failure != null) throw failure;
    final q = query.trim().toLowerCase();
    if (q == 'offline') throw const NoConnectionException();
    if (q == 'error') throw const ServerException(503);
  }
}
