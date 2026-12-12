import 'library_entry.dart';

/// Validation and update rules of the Reading Progress form. Pure, so each
/// rule has a unit test (R36).
abstract final class ProgressRules {
  static const maxPages = 20000;
  static const maxNotes = 500;

  static int? parse(String? text) => int.tryParse((text ?? '').trim());

  /// Total pages: optional, a whole number from 1 to [maxPages].
  static String? totalPagesError(String? text) {
    if ((text ?? '').trim().isEmpty) return null;
    final total = parse(text);
    if (total == null) return 'Enter a whole number';
    if (total < 1 || total > maxPages) return 'From 1 to $maxPages';
    return null;
  }

  /// Current page: required, not above the total; a finished book with a
  /// known total has every page read. Depends on two other fields.
  static String? currentPageError(
    String? text, {
    required String? totalText,
    required ReadingStatus status,
  }) {
    final current = parse(text);
    if (current == null) return 'Enter the page you are on';
    if (current < 0) return 'Cannot be negative';
    final total = totalPagesError(totalText) == null ? parse(totalText) : null;
    if (total != null && current > total) return 'At most $total pages';
    if (status == ReadingStatus.finished && total != null && current < total) {
      return 'A finished book has all $total pages read';
    }
    return null;
  }

  /// A rating needs a book that was started.
  static String? ratingError(int? rating, ReadingStatus status) {
    if (rating == null) return null;
    if (rating < 1 || rating > 5) return 'From 1 to 5 stars';
    if (status == ReadingStatus.want) return 'Rate a book after you start it';
    return null;
  }

  static String? notesError(String? text) =>
      (text ?? '').length > maxNotes ? 'At most $maxNotes characters' : null;

  /// The entry to save. Sets the start and finish dates the first time the
  /// status reaches them.
  static LibraryEntry apply(
    LibraryEntry entry, {
    required ReadingStatus status,
    required int currentPage,
    required int? totalPages,
    required int? rating,
    required String notes,
    required DateTime today,
  }) {
    final day = DateTime(today.year, today.month, today.day);
    final started = status != ReadingStatus.want;
    final finished = status == ReadingStatus.finished;
    return LibraryEntry(
      id: entry.id,
      workKey: entry.workKey,
      title: entry.title,
      author: entry.author,
      coverId: entry.coverId,
      status: status,
      currentPage: currentPage,
      totalPages: totalPages,
      rating: rating,
      notes: notes.trim().isEmpty ? null : notes.trim(),
      startedAt: started ? entry.startedAt ?? day : null,
      finishedAt: finished ? entry.finishedAt ?? day : null,
      updatedAt: day,
    );
  }
}
