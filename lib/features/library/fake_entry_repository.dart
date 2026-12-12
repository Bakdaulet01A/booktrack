import '../../core/api/api_exception.dart';
import 'entry_repository.dart';
import 'library_entry.dart';

/// Deterministic in-memory library for tests and `USE_FAKES=true`.
class FakeEntryRepository implements EntryRepository {
  FakeEntryRepository({
    this.delay = Duration.zero,
    this.failWith,
    List<LibraryEntry>? seed,
  }) : _entries = [...(seed ?? defaultSeed)];

  final Duration delay;

  /// When set, every call throws it.
  ApiException? failWith;

  final List<LibraryEntry> _entries;
  int _nextId = 100;

  static final List<LibraryEntry> defaultSeed = [
    LibraryEntry(
      id: '1',
      workKey: '/works/OL893415W',
      title: 'The Hobbit',
      author: 'J. R. R. Tolkien',
      status: ReadingStatus.reading,
      currentPage: 150,
      totalPages: 310,
      startedAt: DateTime(2026, 12, 1),
      updatedAt: DateTime(2026, 12, 11),
    ),
    LibraryEntry(
      id: '2',
      workKey: '/works/OL45804W',
      title: 'Fantastic Mr Fox',
      author: 'Roald Dahl',
      status: ReadingStatus.finished,
      currentPage: 96,
      totalPages: 96,
      rating: 5,
      finishedAt: DateTime(2026, 11, 20),
      updatedAt: DateTime(2026, 11, 20),
    ),
    const LibraryEntry(
      id: '3',
      workKey: '/works/OL893516W',
      title: 'Children of Dune',
      author: 'Frank Herbert',
      totalPages: 504,
    ),
  ];

  @override
  Future<List<LibraryEntry>> fetchAll() async {
    await _wait();
    return List.unmodifiable(_entries);
  }

  @override
  Future<LibraryEntry> create(LibraryEntry entry) async {
    await _wait();
    final saved = entry.copyWith(id: '${_nextId++}');
    _entries.add(saved);
    return saved;
  }

  @override
  Future<LibraryEntry> update(LibraryEntry entry) async {
    await _wait();
    final index = _entries.indexWhere((e) => e.id == entry.id);
    if (index < 0) throw const NotFoundException();
    _entries[index] = entry;
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    final before = _entries.length;
    _entries.removeWhere((e) => e.id == id);
    if (_entries.length == before) throw const NotFoundException();
  }

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final failure = failWith;
    if (failure != null) throw failure;
  }
}
