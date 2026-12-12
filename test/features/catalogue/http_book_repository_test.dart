import 'dart:convert';

import 'package:booktrack/core/api/api_client.dart';
import 'package:booktrack/core/api/api_exception.dart';
import 'package:booktrack/features/catalogue/http_book_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late List<http.BaseRequest> requests;

  HttpBookRepository repositoryFor(http.Response Function(Uri) answer) {
    requests = [];
    return HttpBookRepository(
      ApiClient(
        MockClient((request) async {
          requests.add(request);
          return answer(request.url);
        }),
        host: 'openlibrary.org',
      ),
    );
  }

  // Shape of docs/api-tests.md #9 (search page 2).
  final page2 = jsonEncode({
    'numFound': 4096,
    'start': 5,
    'docs': [
      {
        'key': '/works/OL82563W',
        'title': "Harry Potter and the Philosopher's Stone",
        'author_name': ['J. K. Rowling'],
        'cover_i': 10521270,
        'first_publish_year': 1997,
      },
    ],
  });

  test(
    'search asks for the page, limit and fields and reads the docs',
    () async {
      final repository = repositoryFor((_) => http.Response(page2, 200));

      final page = await repository.search('harry potter', page: 2, limit: 5);

      final url = requests.single.url;
      expect(url.path, '/search.json');
      expect(url.queryParameters, {
        'q': 'harry potter',
        'page': '2',
        'limit': '5',
        'fields': HttpBookRepository.fields,
      });
      expect(page.numFound, 4096);
      expect(page.page, 2);
      expect(page.books.single.authors, ['J. K. Rowling']);
      expect(requests.single.headers.containsKey('Authorization'), isFalse);
    },
  );

  test('details read the work, description object included', () async {
    final repository = repositoryFor(
      (_) => http.Response(
        jsonEncode({
          'key': '/works/OL45804W',
          'title': 'Fantastic Mr Fox',
          'description': {'type': '/type/text', 'value': 'A fox.'},
          'authors': [
            {
              'author': {'key': '/authors/OL34184A'},
            },
          ],
        }),
        200,
      ),
    );

    final book = await repository.details('/works/OL45804W');

    expect(requests.single.url.path, '/works/OL45804W.json');
    expect(book.description, 'A fox.');
  });

  test('404 for an unknown work is NotFoundException', () {
    final repository = repositoryFor(
      (_) => http.Response('{"error": "notfound"}', 404),
    );

    expect(
      repository.details('/works/OL999999999W'),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('a wrong type is BadResponseException naming the field', () {
    final repository = repositoryFor(
      (_) => http.Response('{"numFound": "many", "docs": []}', 200),
    );

    expect(
      repository.search('x'),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          contains('numFound'),
        ),
      ),
    );
  });

  test('docs that are not a list is BadResponseException', () {
    final repository = repositoryFor(
      (_) => http.Response('{"numFound": 1, "docs": {}}', 200),
    );

    expect(repository.search('x'), throwsA(isA<BadResponseException>()));
  });

  test('500 is ServerException with the status', () {
    final repository = repositoryFor((_) => http.Response('oops', 500));

    expect(
      repository.search('x'),
      throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
    );
  });
}
