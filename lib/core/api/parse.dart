import 'dart:developer';

import 'api_exception.dart';

/// Runs [parse] on a decoded body. A missing field or a wrong type becomes
/// [BadResponseException] naming the resource and the field (R15, F10),
/// and is logged with that field.
T parseBody<T>(String resource, T Function() parse) {
  try {
    return parse();
  } on FormatException catch (error) {
    log('$resource: ${error.message}', name: 'api');
    throw BadResponseException('$resource: ${error.message}');
  } on TypeError catch (error) {
    log('$resource: $error', name: 'api');
    throw BadResponseException('$resource: unexpected shape ($error)');
  }
}

/// The body as a JSON object, or a [FormatException].
Map<String, dynamic> asObject(Object? body) => body is Map<String, dynamic>
    ? body
    : throw FormatException('expected an object, got ${body.runtimeType}');

/// The body as a list of JSON objects, or a [FormatException].
List<Map<String, dynamic>> asObjectList(Object? body) {
  if (body is! List) {
    throw FormatException('expected a list, got ${body.runtimeType}');
  }
  return [for (final item in body) asObject(item)];
}
