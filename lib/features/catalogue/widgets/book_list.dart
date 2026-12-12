import 'package:flutter/material.dart';

import '../../../core/widgets/error_view.dart';
import '../search_model.dart';
import 'book_tile.dart';

/// The results; asks for the next page near the end of the list (F4).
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
    final footer = model.isLoadingMore || model.error != null;
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: RefreshIndicator(
        onRefresh: () => model.search(model.query),
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          itemCount: books.length + (footer ? 1 : 0),
          itemBuilder: (context, index) => index < books.length
              ? BookTile(book: books[index])
              : _Footer(model: model),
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
