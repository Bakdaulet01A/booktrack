import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'entry_repository.dart';
import 'library_entry.dart';

/// The user's library. The list changes only from the server's answer.
class LibraryModel extends ChangeNotifier {
  LibraryModel(this._repository);

  final EntryRepository _repository;

  List<LibraryEntry> _entries = const [];
  bool _loading = false;
  ApiException? _error;
  bool _disposed = false;

  List<LibraryEntry> get entries => _entries;
  bool get isLoading => _loading;
  ApiException? get error => _error;

  /// Number of books being read now; for a badge through `select`.
  int get readingCount =>
      _entries.where((e) => e.status == ReadingStatus.reading).length;

  Future<void> load() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      _entries = await _repository.fetchAll();
    } on ApiException catch (error) {
      _error = error;
    }
    _loading = false;
    _notify();
  }

  /// Returns null on success, or the failure for a SnackBar.
  Future<ApiException?> add(LibraryEntry entry) async {
    try {
      final saved = await _repository.create(entry);
      _entries = [..._entries, saved];
      _notify();
      return null;
    } on ApiException catch (error) {
      return error;
    }
  }

  /// The entry stays in the list when the server refuses.
  Future<ApiException?> remove(String id) async {
    try {
      await _repository.delete(id);
      _entries = [
        for (final e in _entries)
          if (e.id != id) e,
      ];
      _notify();
      return null;
    } on ApiException catch (error) {
      return error;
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
