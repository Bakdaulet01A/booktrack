/// Every failure the data layer can report. Screens switch on it
/// exhaustively, so adding a subclass breaks the build until handled.
sealed class ApiException implements Exception {
  const ApiException();
}

/// No network, DNS failure or the 10-second timeout.
class NoConnectionException extends ApiException {
  const NoConnectionException();
}

/// 401: the token is missing or expired.
class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

/// 404: the resource does not exist.
class NotFoundException extends ApiException {
  const NotFoundException();
}

/// Any other 4xx, with the server's message when it sent one.
class ClientErrorException extends ApiException {
  const ClientErrorException(this.status, [this.message]);

  final int status;
  final String? message;
}

/// 5xx.
class ServerException extends ApiException {
  const ServerException(this.status);

  final int status;
}

/// The body is not the JSON we expect (bad syntax, wrong type, wrong status).
class BadResponseException extends ApiException {
  const BadResponseException(this.detail);

  final String detail;

  @override
  String toString() => 'BadResponseException: $detail';
}
