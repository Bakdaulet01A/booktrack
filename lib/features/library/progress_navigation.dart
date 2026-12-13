import 'package:flutter/material.dart';

import '../../core/app/routes.dart';
import 'library_entry.dart';

/// Opens Reading Progress and uses the entry it returns (R25): the caller
/// confirms what was saved. Nothing happens after Back or a discard
/// (`null`) or when the caller left the tree meanwhile.
Future<void> openProgress(BuildContext context, LibraryEntry entry) async {
  final saved = await Navigator.pushNamed<LibraryEntry>(
    context,
    Routes.progress,
    arguments: entry,
  );
  if (saved == null || !context.mounted) return;
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(savedMessage(saved))));
}

/// "Saved: The Hobbit — 150 of 310 pages", or "… — finished".
String savedMessage(LibraryEntry entry) {
  final total = entry.totalPages;
  final pages = entry.status == ReadingStatus.finished
      ? 'finished'
      : total == null
      ? '${entry.currentPage} pages'
      : '${entry.currentPage} of $total pages';
  return 'Saved: ${entry.title} — $pages';
}
