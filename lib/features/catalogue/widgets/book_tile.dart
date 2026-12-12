import 'package:flutter/material.dart';

import '../book.dart';

/// One search result. Covers come with the real API in Step 3; until then
/// the first letter stands in, so the skeleton makes no network calls.
class BookTile extends StatelessWidget {
  const BookTile({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final year = book.firstPublishYear;
    final pages = book.pageCount;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          child: Text(book.title.isEmpty ? '?' : book.title.characters.first),
        ),
        title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          [book.authorsLabel, if (year != null) '$year'].join(' · '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: pages == null ? null : Text('$pages p.'),
      ),
    );
  }
}
