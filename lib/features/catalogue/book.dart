import '../../core/api/json_read.dart';

/// A work from the Open Library catalogue.
///
/// Built from a search document (`/search.json`) or from a work
/// (`/works/{id}.json`); the two have different field names.
class Book {
  const Book({
    required this.workKey,
    required this.title,
    this.authors = const [],
    this.coverId,
    this.firstPublishYear,
    this.pageCount,
    this.description,
    this.subjects = const [],
  });

  /// One document of `/search.json`: `key`, `title`, `author_name[]`,
  /// `cover_i?`, `first_publish_year?`, `number_of_pages_median?`.
  factory Book.fromSearchJson(Map<String, dynamic> json) => Book(
    workKey: json.read<String>('key'),
    title: json.read<String>('title'),
    authors: _strings(json, 'author_name'),
    coverId: _positive(json.readOrNull<num>('cover_i')),
    firstPublishYear: json.readOrNull<num>('first_publish_year')?.toInt(),
    pageCount: _positive(json.readOrNull<num>('number_of_pages_median')),
  );

  /// `/works/{id}.json`. Authors there are only keys, so names are not
  /// read; `description` is a string or `{type, value}`.
  factory Book.fromWorkJson(Map<String, dynamic> json) {
    final covers = json.readOrNull<List<dynamic>>('covers') ?? const [];
    return Book(
      workKey: json.read<String>('key'),
      title: json.read<String>('title'),
      coverId: covers.firstOrNull is num
          ? _positive(covers.first as num)
          : null,
      description: _description(json['description']),
      subjects: _strings(json, 'subjects'),
    );
  }

  /// The app's own cache format (the inverse of [toJson]).
  factory Book.fromJson(Map<String, dynamic> json) => Book(
    workKey: json.read<String>('workKey'),
    title: json.read<String>('title'),
    authors: _strings(json, 'authors'),
    coverId: json.readOrNull<num>('coverId')?.toInt(),
    firstPublishYear: json.readOrNull<num>('firstPublishYear')?.toInt(),
    pageCount: json.readOrNull<num>('pageCount')?.toInt(),
    description: json.readOrNull<String>('description'),
    subjects: _strings(json, 'subjects'),
  );

  final String workKey;
  final String title;
  final List<String> authors;
  final int? coverId;
  final int? firstPublishYear;
  final int? pageCount;
  final String? description;
  final List<String> subjects;

  /// "Author A, Author B", or "Unknown author".
  String get authorsLabel =>
      authors.isEmpty ? 'Unknown author' : authors.join(', ');

  Map<String, dynamic> toJson() => {
    'workKey': workKey,
    'title': title,
    'authors': authors,
    'coverId': coverId,
    'firstPublishYear': firstPublishYear,
    'pageCount': pageCount,
    'description': description,
    'subjects': subjects,
  };

  Book copyWith({
    String? title,
    List<String>? authors,
    int? coverId,
    int? firstPublishYear,
    int? pageCount,
    String? description,
    List<String>? subjects,
  }) => Book(
    workKey: workKey,
    title: title ?? this.title,
    authors: authors ?? this.authors,
    coverId: coverId ?? this.coverId,
    firstPublishYear: firstPublishYear ?? this.firstPublishYear,
    pageCount: pageCount ?? this.pageCount,
    description: description ?? this.description,
    subjects: subjects ?? this.subjects,
  );

  @override
  bool operator ==(Object other) =>
      other is Book && other.workKey == workKey && other.title == title;

  @override
  int get hashCode => Object.hash(workKey, title);

  static List<String> _strings(Map<String, dynamic> json, String key) {
    final list = json.readOrNull<List<dynamic>>(key) ?? const [];
    return [
      for (final item in list)
        if (item is String) item,
    ];
  }

  /// Open Library uses 0 or -1 for "no cover" in some places.
  static int? _positive(num? value) {
    final number = value?.toInt();
    return number != null && number > 0 ? number : null;
  }

  static String? _description(Object? value) => switch (value) {
    final String text => text,
    {'value': final String text} => text,
    null => null,
    _ => throw FormatException(
      'field "description" expected String or {value}, '
      'got ${value.runtimeType}',
    ),
  };
}

/// One page of search results and the server's total.
class BookPage {
  const BookPage({
    required this.books,
    required this.numFound,
    required this.page,
    this.savedAt,
  });

  final List<Book> books;
  final int numFound;
  final int page;

  /// Set when the page came from the file cache because the network
  /// failed: the time it was saved (F9).
  final DateTime? savedAt;
}
