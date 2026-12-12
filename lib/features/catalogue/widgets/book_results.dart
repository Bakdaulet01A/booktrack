import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/list_status.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/offline_banner.dart';
import '../search_model.dart';
import 'book_list.dart';

/// Loading, error with Retry, empty with an action, or the list (R21, F7).
class BookResults extends StatelessWidget {
  const BookResults({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<SearchModel>();
    return switch (model.status) {
      ListStatus.loading => const LoadingView(),
      ListStatus.error => ErrorView(
        error: model.error ?? const BadResponseException('no error'),
        onRetry: model.retry,
      ),
      ListStatus.empty when model.query.isEmpty => EmptyView(
        icon: Icons.travel_explore_rounded,
        message: 'Search the Open Library catalogue by title or author.',
        actionLabel: 'Try "Tolkien"',
        onAction: () => model.search('Tolkien'),
      ),
      ListStatus.empty => EmptyView(
        icon: Icons.search_off_rounded,
        message: 'No books for "${model.query}".',
        actionLabel: 'Clear search',
        onAction: () => model.search(''),
      ),
      ListStatus.data => Column(
        children: [
          if (model.savedAt case final savedAt?)
            OfflineBanner(
              message: 'Offline: showing saved results.',
              savedAt: savedAt,
              onRetry: () => model.search(model.query),
            ),
          Expanded(child: BookList(model: model)),
        ],
      ),
    };
  }
}
