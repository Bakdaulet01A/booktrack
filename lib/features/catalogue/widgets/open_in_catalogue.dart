import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/env.dart';
import '../../../core/links/link_opener.dart';
import '../book.dart';

/// "Open in Open Library": the book's work page in the browser (R27).
class OpenInCatalogue extends StatefulWidget {
  const OpenInCatalogue({super.key, required this.book});

  final Book book;

  /// `https://openlibrary.org/works/OL…W`.
  static Uri linkFor(Book book) => Uri.https(Env.catalogueHost, book.workKey);

  @override
  State<OpenInCatalogue> createState() => _OpenInCatalogueState();
}

class _OpenInCatalogueState extends State<OpenInCatalogue> {
  bool _opening = false;

  Future<void> _open() async {
    final opener = context.read<LinkOpener>();
    final messenger = ScaffoldMessenger.of(context);
    final link = OpenInCatalogue.linkFor(widget.book);
    setState(() => _opening = true);
    final opened = await opener.open(link);
    if (!mounted) return;
    setState(() => _opening = false);
    if (!opened) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not open the browser. Link: $link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: _opening ? null : _open,
      icon: const Icon(Icons.open_in_new_rounded),
      label: const Text('Open in Open Library'),
    );
  }
}
