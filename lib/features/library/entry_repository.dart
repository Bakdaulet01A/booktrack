import 'library_entry.dart';

/// The user's library on MockAPI `entries`. Throws only ApiException.
abstract interface class EntryRepository {
  Future<List<LibraryEntry>> fetchAll();

  /// Returns the entry as the server stored it, with its new id.
  Future<LibraryEntry> create(LibraryEntry entry);

  Future<LibraryEntry> update(LibraryEntry entry);

  Future<void> delete(String id);
}
