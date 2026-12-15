import 'package:flutter/material.dart';

import '../date_label.dart';

/// Says the list is not live: from the cache (with its save time) or the
/// last loaded list after a failure. Retry tries the network again (F9).
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    super.key,
    required this.message,
    required this.onRetry,
    this.savedAt,
  });

  final String message;
  final DateTime? savedAt;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final saved = savedAt;
    final when = saved == null
        ? ''
        : ' Saved ${saved.dayMonth}, ${saved.timeLabel}.';
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, color: scheme.onTertiaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$message$when',
              style: TextStyle(color: scheme.onTertiaryContainer),
            ),
          ),
          TextButton(
            // The theme's primary is hard to read on tertiaryContainer.
            style: TextButton.styleFrom(
              foregroundColor: scheme.onTertiaryContainer,
              textStyle: const TextStyle(fontWeight: FontWeight.w600),
            ),
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
