import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/list_status.dart';
import '../catalogue/book.dart';
import '../catalogue/book_repository.dart';
import 'entry_repository.dart';
import 'library_stats.dart';

/// Loads the library and the catalogue books behind it, then computes
/// [LibraryStats]. A missing catalogue book only removes its subjects.
class StatsModel extends ChangeNotifier {
  StatsModel(this._entries, this._books, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final EntryRepository _entries;
  final BookRepository _books;
  final DateTime Function() _clock;

  LibraryStats? _stats;
  bool _loading = false;
  ApiException? _error;
  int _missingBooks = 0;
  bool _disposed = false;

  LibraryStats? get stats => _stats;
  ApiException? get error => _error;

  /// Entries whose catalogue book could not be loaded.
  int get missingBooks => _missingBooks;

  ListStatus get status {
    final stats = _stats;
    if (_loading || stats == null && _error == null) return ListStatus.loading;
    if (_error != null || stats == null) return ListStatus.error;
    return stats.total == 0 ? ListStatus.empty : ListStatus.data;
  }

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    _notify();
    try {
      final entries = await _entries.fetchAll();
      final keys = {for (final e in entries) e.workKey};
      final found = await Future.wait(keys.map(_bookOrNull));
      final books = {for (final book in found.nonNulls) book.workKey: book};
      _missingBooks = keys.length - books.length;
      _stats = LibraryStats.compute(entries, books, now: _clock());
    } on ApiException catch (error) {
      _error = error;
    }
    _loading = false;
    _notify();
  }

  Future<Book?> _bookOrNull(String workKey) async {
    try {
      return await _books.details(workKey);
    } on ApiException {
      return null;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
