import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

/// The only class that talks HTTP. One instance per host.
///
/// When [store] is given, every request carries `Authorization: Bearer`
/// read from secure storage; repositories and screens never see the token.
/// Only the auth host gets a store, so other hosts never see the token.
class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    SecureStore? store,
    this.headers = const {},
    this.timeout = const Duration(seconds: 10),
    this.onUnauthorized,
  }) : _tokens = store;

  /// A client with a real network connection, for main.dart.
  factory ApiClient.network({
    required String host,
    SecureStore? store,
    Map<String, String> headers = const {},
    VoidCallback? onUnauthorized,
  }) => ApiClient(
    http.Client(),
    host: host,
    store: store,
    headers: headers,
    onUnauthorized: onUnauthorized,
  );

  final http.Client _client;
  final String host;
  final SecureStore? _tokens;

  /// Sent with every request, for example a User-Agent.
  final Map<String, String> headers;

  /// No answer within this time is [NoConnectionException].
  final Duration timeout;

  /// Called on every 401 before [UnauthorizedException] is thrown, so the
  /// app can send the user to the login screen (F3).
  final VoidCallback? onUnauthorized;

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _request('GET', path, query: query);

  Future<dynamic> post(
    String path,
    Object body, {
    Set<int> expected = const {200, 201},
  }) => _request('POST', path, body: body, expected: expected);

  Future<dynamic> put(String path, Object body) =>
      _request('PUT', path, body: body);

  Future<dynamic> delete(String path, {Set<int> expected = const {200, 204}}) =>
      _request('DELETE', path, expected: expected);

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    Set<int> expected = const {200},
  }) async {
    final uri = Uri.https(host, path, query);
    final request = http.Request(method, uri)
      ..headers.addAll(await _headers(hasBody: body != null));
    if (body != null) request.body = jsonEncode(body);

    final response = await _send(request);
    _check(response, expected);
    return _decode(response);
  }

  Future<Map<String, String>> _headers({required bool hasBody}) async {
    final token = await _tokens?.readToken();
    return {
      ...headers,
      'Accept': 'application/json',
      if (hasBody) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> _send(http.Request request) async {
    final watch = Stopwatch()..start();
    try {
      final streamed = await _client.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamed)
          .timeout(timeout);
      _log(request, response.statusCode, watch);
      return response;
    } on SocketException {
      _log(request, null, watch);
      throw const NoConnectionException();
    } on TimeoutException {
      _log(request, null, watch);
      throw const NoConnectionException();
    } on http.ClientException {
      _log(request, null, watch);
      throw const NoConnectionException();
    }
  }

  /// Debug only: method, path, status and time. Never headers, so never the token.
  void _log(http.Request request, int? status, Stopwatch watch) {
    if (!kDebugMode) return;
    log(
      '${request.method} ${request.url.path} '
      '${status ?? 'no connection'} ${watch.elapsedMilliseconds} ms',
      name: 'api',
    );
  }

  void _check(http.Response response, Set<int> expected) {
    final status = response.statusCode;
    if (status == 401) {
      onUnauthorized?.call();
      throw const UnauthorizedException();
    }
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    if (status >= 400) {
      throw ClientErrorException(status, _serverMessage(response.body));
    }
    if (!expected.contains(status)) {
      throw BadResponseException('expected $expected, got $status');
    }
  }

  dynamic _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      // JSON is UTF-8 even when the server forgets the charset.
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (error) {
      throw BadResponseException('invalid JSON: ${error.message}');
    }
  }

  String? _serverMessage(String body) {
    try {
      final json = jsonDecode(body);
      if (json is Map<String, dynamic> && json['message'] is String) {
        return json['message'] as String;
      }
      return null;
    } on FormatException {
      return null;
    }
  }
}
