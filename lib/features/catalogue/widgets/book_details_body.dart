import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/book_cover.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/error_view.dart';
import '../../library/library_entry.dart';
import '../../library/library_model.dart';
import '../../library/progress_navigation.dart';
import '../book.dart';
import 'open_in_catalogue.dart';

/// Cover beside the text from 600 px, above it on phones (F6).
class BookDetailsBody extends StatelessWidget {
  const BookDetailsBody({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        final cover = BookCover(
          title: book.title,
          coverId: book.coverId,
          width: wide ? 200 : 140,
        );
        final info = _BookInfo(book: book);
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    cover,
                    const SizedBox(width: 28),
                    Expanded(child: info),
                  ],
                )
              : Column(children: [cover, const SizedBox(height: 20), info]),
        );
      },
    );
  }
}

class _BookInfo extends StatelessWidget {
  const _BookInfo({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final year = book.firstPublishYear;
    final pages = book.pageCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(book.title, style: text.headlineSmall),
        const SizedBox(height: 4),
        Text(book.authorsLabel, style: text.titleMedium),
        const SizedBox(height: 8),
        Text(
          [
            year == null ? 'Year unknown' : 'First published $year',
            pages == null ? 'pages unknown' : '$pages pages',
          ].join(' · '),
        ),
        const SizedBox(height: 16),
        _LibraryAction(book: book),
        const SizedBox(height: 4),
        OpenInCatalogue(book: book),
        const SizedBox(height: 12),
        if (book.subjects.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in book.subjects.take(8)) Chip(label: Text(s)),
            ],
          ),
        const SizedBox(height: 16),
        Text('About this book', style: text.titleMedium),
        const SizedBox(height: 6),
        Text(book.description ?? 'No description in the catalogue.'),
      ],
    );
  }
}

/// "Add to library", or "Update progress" when the book is already there.
class _LibraryAction extends StatelessWidget {
  const _LibraryAction({required this.book});

  final Book book;

  Future<void> _add(BuildContext context) async {
    final library = context.read<LibraryModel>();
    final messenger = ScaffoldMessenger.of(context);
    final error = await library.add(
      LibraryEntry(
        id: '',
        workKey: book.workKey,
        title: book.title,
        author: book.authors.isEmpty ? null : book.authors.first,
        coverId: book.coverId,
        totalPages: book.pageCount,
        updatedAt: DateTime.now(),
      ),
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          error == null ? 'Added to My Library' : ErrorView.messageFor(error),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryModel>();
    final entry = library.entryFor(book.workKey);
    if (entry != null) {
      return FilledButton.tonalIcon(
        onPressed: () => openProgress(context, entry),
        icon: const Icon(Icons.edit_note_rounded),
        label: const Text('In your library · Update progress'),
      );
    }
    return BusyButton(
      label: 'Add to library',
      busy: library.isSaving,
      onPressed: () => _add(context),
    );
  }
}
