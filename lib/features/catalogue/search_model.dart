import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/list_status.dart';
import 'book.dart';
import 'book_repository.dart';

/// Search-as-you-type over the catalogue with the server's own paging (F4).
class SearchModel extends ChangeNotifier {
  SearchModel(
    this._repository, {
    this.debounce = const Duration(milliseconds: 400),
    this.pageSize = 20,
  });

  final BookRepository _repository;
  final Duration debounce;
  final int pageSize;

  Timer? _timer;
  int _generation = 0;
  bool _disposed = false;

  String _query = '';
  List<Book> _books = const [];
  int _page = 0;
  int _numFound = 0;
  bool _loading = false;
  bool _loadingMore = false;
  ApiException? _error;
  DateTime? _savedAt;

  String get query => _query;

  /// Not null when the list came from the file cache (offline): when it
  /// was saved. The screen shows the offline banner with this time.
  DateTime? get savedAt => _savedAt;
  List<Book> get books => _books;
  int get numFound => _numFound;
  ApiException? get error => _error;
  bool get isLoadingMore => _loadingMore;

  /// More pages exist when the last page was full and the total is not
  /// reached; `numFound` alone can change between pages.
  bool get hasMore =>
      _books.length < _numFound && _books.length == _page * pageSize;

  ListStatus get status {
    if (_loading) return ListStatus.loading;
    if (_error != null && _books.isEmpty) return ListStatus.error;
    if (_books.isEmpty) return ListStatus.empty;
    return ListStatus.data;
  }

  /// Called on every keystroke; only the last text within [debounce] runs.
  void onQueryChanged(String text) {
    _timer?.cancel();
    _timer = Timer(debounce, () => search(text));
  }

  /// Runs at once (submit, retry, a suggestion chip).
  Future<void> search(String text) async {
    _timer?.cancel();
    _query = text.trim();
    final generation = ++_generation;
    _books = const [];
    _page = 0;
    _numFound = 0;
    _error = null;
    _savedAt = null;
    _loadingMore = false;
    if (_query.isEmpty) {
      _loading = false;
      return _notify();
    }
    _loading = true;
    _notify();
    try {
      final result = await _repository.search(_query, limit: pageSize);
      if (generation != _generation) return; // a newer query won (R12)
      _books = result.books;
      _page = result.page;
      _numFound = result.numFound;
      _savedAt = result.savedAt;
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _error = error;
    }
    _loading = false;
    _notify();
  }

  Future<void> loadMore() async {
    if (_loading || _loadingMore || !hasMore) return;
    final generation = _generation;
    _loadingMore = true;
    _error = null;
    _notify();
    try {
      final result = await _repository.search(
        _query,
        page: _page + 1,
        limit: pageSize,
      );
      if (generation != _generation) return;
      _books = [..._books, ...result.books];
      _page = result.page;
      _numFound = result.numFound;
    } on ApiException catch (error) {
      if (generation != _generation) return;
      _error = error; // the loaded books stay; the list shows Retry
    }
    _loadingMore = false;
    _notify();
  }

  Future<void> retry() => _books.isEmpty ? search(_query) : loadMore();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
