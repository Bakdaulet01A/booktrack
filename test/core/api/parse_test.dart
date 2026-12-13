import 'package:booktrack/core/api/api_exception.dart';
import 'package:booktrack/core/api/parse.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a FormatException becomes BadResponseException with the field', () {
    expect(
      () => parseBody('entries', () => throw const FormatException('title')),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          'entries: title',
        ),
      ),
    );
  });

  test(
    'a TypeError (wrong JSON type in a cast) becomes BadResponseException',
    () {
      final Object json = DateTime(2026);
      expect(
        () => parseBody('work', () => json as String),
        throwsA(
          isA<BadResponseException>().having(
            (e) => e.detail,
            'detail',
            startsWith('work: unexpected shape'),
          ),
        ),
      );
    },
  );

  test('asObject / asObjectList reject other shapes', () {
    expect(() => asObject([1]), throwsFormatException);
    expect(() => asObjectList({'a': 1}), throwsFormatException);
    expect(asObjectList([<String, dynamic>{}]), hasLength(1));
  });
}
