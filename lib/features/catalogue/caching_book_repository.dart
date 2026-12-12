import '../../core/api/api_exception.dart';
import '../../core/api/json_read.dart';
import '../../core/storage/file_cache.dart';
import 'book.dart';
import 'book_repository.dart';

/// Saves every catalogue answer to the file cache and answers from it when
/// there is no connection (F9). Other errors pass through.
class CachingBookRepository implements BookRepository {
  CachingBookRepository(this._inner, this._cache);

  final BookRepository _inner;
  final FileCache _cache;

  @override
  Future<BookPage> search(String query, {int page = 1, int limit = 20}) async {
    final key = 'search ${query.trim()} $limit $page';
    try {
      final result = await _inner.search(query, page: page, limit: limit);
      await _cache.write(key, {
        'numFound': result.numFound,
        'books': [for (final book in result.books) book.toJson()],
      });
      return result;
    } on NoConnectionException {
      final cached = await _cache.read(key);
      if (cached == null) rethrow;
      return _pageFrom(cached, page) ?? (throw const NoConnectionException());
    }
  }

  @override
  Future<Book> details(String workKey) async {
    final key = 'work $workKey';
    try {
      final book = await _inner.details(workKey);
      await _cache.write(key, book.toJson());
      return book;
    } on NoConnectionException {
      final data = (await _cache.read(key))?.data;
      if (data is! Map<String, dynamic>) rethrow;
      return _parsed(() => Book.fromJson(data)) ??
          (throw const NoConnectionException());
    }
  }

  BookPage? _pageFrom(CacheEntry cached, int page) {
    final data = cached.data;
    if (data is! Map<String, dynamic>) return null;
    return _parsed(
      () => BookPage(
        books: [
          for (final item in data.read<List<dynamic>>('books'))
            Book.fromJson(item as Map<String, dynamic>),
        ],
        numFound: data.read<num>('numFound').toInt(),
        page: page,
        savedAt: cached.savedAt,
      ),
    );
  }

  /// A cache file from an older app version is treated as a miss.
  static T? _parsed<T>(T Function() parse) {
    try {
      return parse();
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
