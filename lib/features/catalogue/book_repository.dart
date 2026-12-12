import 'book.dart';

/// The Open Library catalogue. Throws only ApiException subclasses.
abstract interface class BookRepository {
  /// One page of `/search.json?q=&page=&limit=`; [page] starts at 1.
  Future<BookPage> search(String query, {int page = 1, int limit = 20});

  /// `/works/{id}.json` for [workKey] such as `/works/OL45804W`.
  Future<Book> details(String workKey);
}
