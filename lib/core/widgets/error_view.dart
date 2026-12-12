import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import 'centered_scroll.dart';

/// The error state with Retry, shared by every list (R21).
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  /// Exhaustive on purpose: no default, so a new ApiException subclass
  /// does not compile until it has its own message (R6).
  static String messageFor(ApiException error) => switch (error) {
    NoConnectionException() => 'No connection. Check the network and retry.',
    UnauthorizedException() => 'Your session has expired. Sign in again.',
    NotFoundException() => 'Nothing was found on the server.',
    ClientErrorException(:final status, :final message) =>
      message ?? 'The request was rejected ($status).',
    ServerException(:final status) =>
      'The server failed ($status). Try again later.',
    BadResponseException() => 'The server sent data the app cannot read.',
  };

  static IconData iconFor(ApiException error) => switch (error) {
    NoConnectionException() => Icons.wifi_off_rounded,
    UnauthorizedException() => Icons.lock_outline_rounded,
    NotFoundException() => Icons.search_off_rounded,
    ClientErrorException() => Icons.block_rounded,
    ServerException() => Icons.cloud_off_rounded,
    BadResponseException() => Icons.report_gmailerrorred_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CenteredScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconFor(error), size: 56, color: scheme.error),
          const SizedBox(height: 16),
          Text(
            messageFor(error),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 20),
          FilledButton.tonalIcon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
