import '../../core/api/api_client.dart';
import '../../core/api/parse.dart';
import 'entry_repository.dart';
import 'library_entry.dart';

/// MockAPI `entries`: GET, POST (201), PUT, DELETE. No token is sent.
class HttpEntryRepository implements EntryRepository {
  HttpEntryRepository(this._client, {required String basePath})
    : _path = '$basePath/entries';

  final ApiClient _client;
  final String _path;

  @override
  Future<List<LibraryEntry>> fetchAll() async {
    final body = await _client.get(_path);
    return parseBody('entries', () {
      return [
        for (final json in asObjectList(body)) LibraryEntry.fromJson(json),
      ];
    });
  }

  @override
  Future<LibraryEntry> create(LibraryEntry entry) async {
    final body = await _client.post(
      _path,
      entry.toJson(),
      expected: const {201},
    );
    return parseBody('entries', () => LibraryEntry.fromJson(asObject(body)));
  }

  @override
  Future<LibraryEntry> update(LibraryEntry entry) async {
    final body = await _client.put('$_path/${entry.id}', entry.toJson());
    return parseBody('entries', () => LibraryEntry.fromJson(asObject(body)));
  }

  @override
  Future<void> delete(String id) async {
    await _client.delete('$_path/$id', expected: const {200});
  }
}
