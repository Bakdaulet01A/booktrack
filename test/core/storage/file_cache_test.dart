import 'dart:io';

import 'package:booktrack/core/storage/file_cache.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  late FileCache cache;
  final now = DateTime(2026, 12, 12, 14, 5);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('booktrack_cache');
    cache = FileCache(() async => directory, clock: () => now);
  });

  tearDown(() => directory.delete(recursive: true));

  test('writes JSON with the save time and reads it back', () async {
    await cache.write('search Tolkien 20 1', {'numFound': 3});

    final entry = await cache.read('search Tolkien 20 1');

    expect(entry?.data, {'numFound': 3});
    expect(entry?.savedAt, now);
  });

  test('a missing key is a miss', () async {
    expect(await cache.read('nothing'), isNull);
  });

  test('a broken file is a miss, not a crash', () async {
    await cache.write('work x', {'a': 1});
    final file = directory.listSync(recursive: true).whereType<File>().single;
    await file.writeAsString('{not json');

    expect(await cache.read('work x'), isNull);
  });
}
