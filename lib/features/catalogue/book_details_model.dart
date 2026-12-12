import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_repository.dart';

/// One book: the search result at once, then the work's description,
/// subjects and cover merged in.
class BookDetailsModel extends ChangeNotifier {
  BookDetailsModel(this._repository, Book initial) : _book = initial;

  final BookRepository _repository;

  Book _book;
  bool _loading = false;
  bool _loaded = false;
  ApiException? _error;
  bool _disposed = false;

  Book get book => _book;
  bool get isLoading => _loading || !_loaded && _error == null;
  ApiException? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      final work = await _repository.details(_book.workKey);
      _book = merge(_book, work);
      _loaded = true;
    } on ApiException catch (error) {
      _error = error;
    }
    _loading = false;
    _notify();
  }

  /// Search fields win (the work has no author names); the work adds the
  /// description, subjects and, when missing, the cover.
  static Book merge(Book search, Book work) => search.copyWith(
    description: work.description,
    subjects: work.subjects.isEmpty ? null : work.subjects,
    coverId: search.coverId ?? work.coverId,
    pageCount: search.pageCount ?? work.pageCount,
  );

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
