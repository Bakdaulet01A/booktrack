import 'package:flutter/material.dart';

import '../../../core/widgets/column_list.dart';
import '../../../core/widgets/error_view.dart';
import '../search_model.dart';
import 'book_tile.dart';

/// The results: one column on phones, more from 600 px (F6). Asks for the
/// next page near the end (F4).
class BookList extends StatelessWidget {
  const BookList({super.key, required this.model});

  final SearchModel model;

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.extentAfter < 400) model.loadMore();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final books = model.books;
    final footer = model.isLoadingMore || model.error != null
        ? _Footer(model: model)
        : null;
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: RefreshIndicator(
        onRefresh: () => model.search(model.query),
        child: LayoutBuilder(
          builder: (context, constraints) => ColumnList(
            // One column on phones, two or three from 600 px (F6).
            columns: constraints.maxWidth < 600
                ? 1
                : (constraints.maxWidth ~/ 380).clamp(2, 3),
            itemCount: books.length,
            itemBuilder: (_, i) => BookTile(book: books[i]),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            footer: footer,
          ),
        ),
      ),
    );
  }
}

/// A spinner while the next page loads, or its error with Retry.
class _Footer extends StatelessWidget {
  const _Footer({required this.model});

  final SearchModel model;

  @override
  Widget build(BuildContext context) {
    final error = model.error;
    if (error == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return ListTile(
      leading: Icon(ErrorView.iconFor(error)),
      title: Text(ErrorView.messageFor(error)),
      trailing: TextButton(onPressed: model.retry, child: const Text('Retry')),
    );
  }
}
