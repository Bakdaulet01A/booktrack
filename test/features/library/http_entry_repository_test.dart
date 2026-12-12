import 'dart:convert';

import 'package:booktrack/core/api/api_client.dart';
import 'package:booktrack/core/api/api_exception.dart';
import 'package:booktrack/features/library/http_entry_repository.dart';
import 'package:booktrack/features/library/library_entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late List<http.Request> requests;

  HttpEntryRepository repositoryFor(http.Response Function(http.Request) a) {
    requests = [];
    return HttpEntryRepository(
      ApiClient(
        MockClient((request) async {
          requests.add(request);
          return a(request);
        }),
        host: '6b1af0e311ecea21e8b6c632.mockapi.io',
      ),
      basePath: '/api/v1',
    );
  }

  final hobbit = {
    'workKey': '/works/OL893415W',
    'title': 'The Hobbit',
    'author': 'J. R. R. Tolkien',
    'coverId': null,
    'status': 'reading',
    'currentPage': 50,
    'totalPages': 310,
    'id': '2',
  };

  test(
    'fetchAll reads the list from /api/v1/entries without a token',
    () async {
      final repository = repositoryFor(
        (_) => http.Response(jsonEncode([hobbit]), 200),
      );

      final entries = await repository.fetchAll();

      expect(requests.single.method, 'GET');
      expect(requests.single.url.path, '/api/v1/entries');
      expect(requests.single.headers.containsKey('Authorization'), isFalse);
      expect(entries.single.title, 'The Hobbit');
    },
  );

  test('create POSTs the body and expects 201', () async {
    final repository = repositoryFor(
      (_) => http.Response(jsonEncode({...hobbit, 'id': '7'}), 201),
    );

    final saved = await repository.create(
      LibraryEntry.fromJson(hobbit).copyWith(id: ''),
    );

    expect(requests.single.method, 'POST');
    final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
    expect(body['title'], 'The Hobbit');
    expect(body.containsKey('id'), isFalse);
    expect(saved.id, '7');
  });

  test('update PUTs to the entry id', () async {
    final repository = repositoryFor(
      (_) => http.Response(jsonEncode({...hobbit, 'currentPage': 150}), 200),
    );

    final saved = await repository.update(
      LibraryEntry.fromJson(hobbit).copyWith(currentPage: 150),
    );

    expect(requests.single.method, 'PUT');
    expect(requests.single.url.path, '/api/v1/entries/2');
    expect(saved.currentPage, 150);
  });

  test('delete of a missing id is NotFoundException ("Not found" body)', () {
    final repository = repositoryFor((_) => http.Response('"Not found"', 404));

    expect(repository.delete('2'), throwsA(isA<NotFoundException>()));
  });

  test('a list item with a wrong type is BadResponseException', () {
    final repository = repositoryFor(
      (_) => http.Response(
        jsonEncode([
          {...hobbit, 'title': 5},
        ]),
        200,
      ),
    );

    expect(
      repository.fetchAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          contains('title'),
        ),
      ),
    );
  });

  test('a missing required field is BadResponseException', () {
    final repository = repositoryFor(
      (_) => http.Response(
        jsonEncode([
          {'title': 'No id'},
        ]),
        200,
      ),
    );

    expect(repository.fetchAll(), throwsA(isA<BadResponseException>()));
  });
}
