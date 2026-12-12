/// Typed reads from a JSON object. A wrong type throws a [FormatException]
/// that names the field, so the repository can report which field broke.
extension JsonRead on Map<String, dynamic> {
  T read<T>(String key) {
    final value = this[key];
    if (value is T) return value;
    throw FormatException('field "$key" expected $T, got ${value.runtimeType}');
  }

  T? readOrNull<T>(String key) {
    final value = this[key];
    if (value == null || value is T) return value as T?;
    throw FormatException('field "$key" expected $T, got ${value.runtimeType}');
  }
}
