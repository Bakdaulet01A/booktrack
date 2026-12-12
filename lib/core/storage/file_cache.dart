import 'dart:convert';
import 'dart:io';

/// A cached JSON value and when it was written.
typedef CacheEntry = ({Object? data, DateTime savedAt});

/// JSON files in the documents directory, each with its save time (R30).
/// A broken file reads as a miss, never as a crash.
class FileCache {
  FileCache(this._directory, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final Future<Directory> Function() _directory;
  final DateTime Function() _clock;

  Future<void> write(String key, Object? data) async {
    final file = await _file(key);
    await file.parent.create(recursive: true);
    await file.writeAsString(
      jsonEncode({'savedAt': _clock().toIso8601String(), 'data': data}),
    );
  }

  Future<CacheEntry?> read(String key) async {
    final file = await _file(key);
    if (!await file.exists()) return null;
    try {
      final json = jsonDecode(await file.readAsString());
      if (json is! Map<String, dynamic>) return null;
      final savedAt = DateTime.tryParse('${json['savedAt']}');
      if (savedAt == null) return null;
      return (data: json['data'], savedAt: savedAt);
    } on FormatException {
      return null;
    }
  }

  Future<File> _file(String key) async {
    final directory = await _directory();
    final safe = key.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_');
    return File('${directory.path}/cache/$safe.json');
  }
}
