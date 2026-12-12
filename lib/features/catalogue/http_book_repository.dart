import '../../core/api/api_client.dart';
import '../../core/api/json_read.dart';
import '../../core/api/parse.dart';
import 'book.dart';
import 'book_repository.dart';

/// Open Library: `/search.json` with its own paging, `/works/{id}.json`.
class HttpBookRepository implements BookRepository {
  HttpBookRepository(this._client);

  final ApiClient _client;

  /// Only the fields the app shows, so pages stay small.
  static const fields =
      'key,title,author_name,cover_i,first_publish_year,number_of_pages_median';

  @override
  Future<BookPage> search(String query, {int page = 1, int limit = 20}) async {
    final body = await _client.get(
      '/search.json',
      query: {'q': query, 'page': '$page', 'limit': '$limit', 'fields': fields},
    );
    return parseBody('search', () {
      final json = asObject(body);
      return BookPage(
        books: [
          for (final doc in asObjectList(json['docs']))
            Book.fromSearchJson(doc),
        ],
        numFound: json.read<num>('numFound').toInt(),
        page: page,
      );
    });
  }

  @override
  Future<Book> details(String workKey) async {
    final body = await _client.get('$workKey.json');
    return parseBody('work', () => Book.fromWorkJson(asObject(body)));
  }
}
