import '../catalogue/book.dart';
import 'library_entry.dart';

/// Reading statistics. Joins each library entry with its catalogue book
/// (F5): page counts the entry lacks and the subjects come from the book.
class LibraryStats {
  const LibraryStats({
    required this.total,
    required this.byStatus,
    required this.pagesRead,
    required this.pagesPlanned,
    required this.finishedThisMonth,
    required this.averageProgress,
    required this.topSubjects,
  });

  factory LibraryStats.compute(
    List<LibraryEntry> entries,
    Map<String, Book> books, {
    required DateTime now,
  }) {
    var pagesRead = 0;
    var pagesPlanned = 0;
    var finishedThisMonth = 0;
    final progress = <double>[];
    final subjects = <String, int>{};
    for (final entry in entries) {
      final book = books[entry.workKey];
      final total = entry.totalPages ?? book?.pageCount;
      pagesRead += entry.currentPage;
      pagesPlanned += total ?? 0;
      final done = entry.finishedAt;
      if (entry.isFinished &&
          done != null &&
          done.year == now.year &&
          done.month == now.month) {
        finishedThisMonth++;
      }
      if (entry.status == ReadingStatus.reading && total != null && total > 0) {
        progress.add((entry.currentPage / total).clamp(0, 1).toDouble());
      }
      for (final subject in book?.subjects ?? const <String>[]) {
        subjects.update(subject, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    final ranked = subjects.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return LibraryStats(
      total: entries.length,
      byStatus: {
        for (final status in ReadingStatus.values)
          status: entries.where((e) => e.status == status).length,
      },
      pagesRead: pagesRead,
      pagesPlanned: pagesPlanned,
      finishedThisMonth: finishedThisMonth,
      averageProgress: progress.isEmpty
          ? 0
          : progress.reduce((a, b) => a + b) / progress.length,
      topSubjects: [
        for (final e in ranked.take(5)) (subject: e.key, count: e.value),
      ],
    );
  }

  final int total;
  final Map<ReadingStatus, int> byStatus;
  final int pagesRead;

  /// Sum of known page counts, from the entry or else the catalogue.
  final int pagesPlanned;
  final int finishedThisMonth;

  /// Mean progress of the books being read now, 0.0–1.0.
  final double averageProgress;
  final List<({String subject, int count})> topSubjects;
}
