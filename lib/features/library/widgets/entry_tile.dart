import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/app/routes.dart';
import '../../../core/widgets/book_cover.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/error_view.dart';
import '../library_entry.dart';
import '../library_model.dart';
import 'shelf_filter.dart';

/// One library book: progress, shelf, edit on tap, delete with a question.
class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry});

  final LibraryEntry entry;

  Future<void> _delete(BuildContext context) async {
    final library = context.read<LibraryModel>();
    final messenger = ScaffoldMessenger.of(context);
    final sure = await ConfirmDialog.show(
      context,
      title: 'Remove "${entry.title}"?',
      message: 'Its reading progress and notes will be deleted.',
      confirmLabel: 'Remove',
    );
    if (!sure) return;
    final error = await library.remove(entry.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          error == null
              ? 'Removed from My Library'
              : ErrorView.messageFor(error),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final total = entry.totalPages;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.pushNamed(context, Routes.progress, arguments: entry),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCover(title: entry.title, coverId: entry.coverId, width: 52),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium,
                    ),
                    Text(
                      entry.author ?? 'Unknown author',
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: entry.progress,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${ShelfFilter.label(entry.status)} · '
                      '${entry.currentPage} / ${total ?? '?'} pages',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remove',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => _delete(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
