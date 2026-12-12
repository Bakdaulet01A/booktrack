import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/list_status.dart';
import 'entry_repository.dart';
import 'library_entry.dart';

/// The user's library. The list changes only from the server's answer.
class LibraryModel extends ChangeNotifier {
  LibraryModel(this._repository);

  final EntryRepository _repository;

  /// Returned when a save is started while another is in flight (R26).
  static const busy = ClientErrorException(409, 'Another save is running.');

  List<LibraryEntry> _entries = const [];
  bool _loading = false;
  bool _loaded = false;
  bool _saving = false;
  ApiException? _error;
  ReadingStatus? _filter;
  bool _disposed = false;

  List<LibraryEntry> get entries => _entries;
  bool get isSaving => _saving;
  ApiException? get error => _error;

  /// null shows every status.
  ReadingStatus? get filter => _filter;

  /// The filtered view; the loaded list itself is never changed by it.
  List<LibraryEntry> get visibleEntries => [
    for (final e in _entries)
      if (_filter == null || e.status == _filter) e,
  ];

  ListStatus get status {
    if (_loading || !_loaded && _error == null) return ListStatus.loading;
    if (_error != null && _entries.isEmpty) return ListStatus.error;
    if (visibleEntries.isEmpty) return ListStatus.empty;
    return ListStatus.data;
  }

  /// Number of books being read now; for the tab badge through `select`.
  int get readingCount =>
      _entries.where((e) => e.status == ReadingStatus.reading).length;

  LibraryEntry? entryFor(String workKey) {
    for (final e in _entries) {
      if (e.workKey == workKey) return e;
    }
    return null;
  }

  void setFilter(ReadingStatus? status) {
    if (status == _filter) return;
    _filter = status;
    _notify();
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      _entries = await _repository.fetchAll();
      _loaded = true;
    } on ApiException catch (error) {
      _error = error;
    }
    _loading = false;
    _notify();
  }

  /// Returns null on success, or the failure for a SnackBar.
  Future<ApiException?> add(LibraryEntry entry) => _save(() async {
    final saved = await _repository.create(entry);
    _entries = [..._entries, saved];
  });

  Future<ApiException?> update(LibraryEntry entry) => _save(() async {
    final saved = await _repository.update(entry);
    _entries = [for (final e in _entries) e.id == saved.id ? saved : e];
  });

  /// The entry stays in the list when the server refuses.
  Future<ApiException?> remove(String id) => _save(() async {
    await _repository.delete(id);
    _entries = [
      for (final e in _entries)
        if (e.id != id) e,
    ];
  });

  Future<ApiException?> _save(Future<void> Function() action) async {
    if (_saving) return busy;
    _saving = true;
    _notify();
    ApiException? failure;
    try {
      await action();
    } on ApiException catch (error) {
      failure = error;
    }
    _saving = false;
    _notify();
    return failure;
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
