import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'book_details_model.dart';
import 'widgets/book_details_body.dart';

/// One book from the catalogue, with "Add to library".
class BookDetailsScreen extends StatelessWidget {
  const BookDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<BookDetailsModel>();
    final error = model.error;
    return Scaffold(
      appBar: AppBar(title: const Text('Book')),
      body: switch (error) {
        // F10: 404 is "gone, go back", not a Retry.
        NotFoundException() => EmptyView(
          icon: Icons.menu_book_outlined,
          message: 'This book is no longer in the catalogue.',
          actionLabel: 'Go back',
          onAction: () => Navigator.pop(context),
        ),
        final ApiException error => ErrorView(
          error: error,
          onRetry: model.load,
        ),
        null when model.isLoading => const LoadingView(),
        null => BookDetailsBody(book: model.book),
      },
    );
  }
}
