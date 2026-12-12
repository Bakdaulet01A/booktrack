import '../../core/api/json_read.dart';

/// Where a book is on the user's shelf.
enum ReadingStatus {
  want,
  reading,
  finished;

  /// Unknown values (the MockAPI seed row has `"status 1"`) fall back to
  /// [want] instead of breaking the whole list.
  static ReadingStatus fromJson(String? value) => values.firstWhere(
    (status) => status.name == value,
    orElse: () => ReadingStatus.want,
  );
}

/// One book in the user's library, stored on MockAPI `entries`.
class LibraryEntry {
  const LibraryEntry({
    required this.id,
    required this.workKey,
    required this.title,
    this.author,
    this.coverId,
    this.status = ReadingStatus.want,
    this.currentPage = 0,
    this.totalPages,
    this.rating,
    this.notes,
    this.startedAt,
    this.finishedAt,
    this.updatedAt,
  });

  factory LibraryEntry.fromJson(Map<String, dynamic> json) {
    final cover = json.readOrNull<num>('coverId')?.toInt();
    final rating = json.readOrNull<num>('rating')?.toInt();
    return LibraryEntry(
      id: json.read<String>('id'),
      workKey: json.read<String>('workKey'),
      title: json.read<String>('title'),
      author: json.readOrNull<String>('author'),
      coverId: cover != null && cover > 0 ? cover : null,
      status: ReadingStatus.fromJson(json.readOrNull<String>('status')),
      currentPage: json.readOrNull<num>('currentPage')?.toInt() ?? 0,
      totalPages: json.readOrNull<num>('totalPages')?.toInt(),
      rating: rating != null && rating >= 1 && rating <= 5 ? rating : null,
      notes: json.readOrNull<String>('notes'),
      startedAt: _date(json.readOrNull<String>('startedAt')),
      finishedAt: _date(json.readOrNull<String>('finishedAt')),
      updatedAt: _date(json.readOrNull<String>('updatedAt')),
    );
  }

  /// Empty for an entry that is not saved yet.
  final String id;
  final String workKey;
  final String title;
  final String? author;
  final int? coverId;
  final ReadingStatus status;
  final int currentPage;
  final int? totalPages;

  /// 1–5, or null when not rated.
  final int? rating;
  final String? notes;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final DateTime? updatedAt;

  /// 0.0–1.0; 0 when the page count is unknown.
  double get progress {
    final total = totalPages;
    if (total == null || total <= 0) return 0;
    return (currentPage / total).clamp(0, 1).toDouble();
  }

  int? get pagesLeft {
    final total = totalPages;
    return total == null ? null : (total - currentPage).clamp(0, total);
  }

  bool get isFinished => status == ReadingStatus.finished;

  /// The body for POST / PUT. `id` is assigned by the server.
  Map<String, dynamic> toJson() => {
    'workKey': workKey,
    'title': title,
    'author': author,
    'coverId': coverId,
    'status': status.name,
    'currentPage': currentPage,
    'totalPages': totalPages,
    'rating': rating,
    'notes': notes,
    'startedAt': _format(startedAt),
    'finishedAt': _format(finishedAt),
    'updatedAt': _format(updatedAt),
  };

  LibraryEntry copyWith({
    String? id,
    ReadingStatus? status,
    int? currentPage,
    int? totalPages,
    int? rating,
    String? notes,
    DateTime? startedAt,
    DateTime? finishedAt,
    DateTime? updatedAt,
  }) => LibraryEntry(
    id: id ?? this.id,
    workKey: workKey,
    title: title,
    author: author,
    coverId: coverId,
    status: status ?? this.status,
    currentPage: currentPage ?? this.currentPage,
    totalPages: totalPages ?? this.totalPages,
    rating: rating ?? this.rating,
    notes: notes ?? this.notes,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt ?? this.finishedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  /// Dates are sent as `YYYY-MM-DD`; anything unparseable reads as null.
  static DateTime? _date(String? value) =>
      value == null ? null : DateTime.tryParse(value);

  static String? _format(DateTime? date) =>
      date?.toIso8601String().substring(0, 10);
}
