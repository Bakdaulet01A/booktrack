import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/app/home_tabs.dart';
import '../../core/list_status.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/offline_banner.dart';
import '../profile/settings_model.dart';
import 'library_model.dart';
import 'widgets/entry_list.dart';
import 'widgets/shelf_filter.dart';

/// The user's books, filtered by shelf.
class MyLibraryScreen extends StatefulWidget {
  const MyLibraryScreen({super.key});

  @override
  State<MyLibraryScreen> createState() => _MyLibraryScreenState();
}

class _MyLibraryScreenState extends State<MyLibraryScreen> {
  @override
  void initState() {
    super.initState();
    // After the first frame: notifying during build is not allowed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final library = context.read<LibraryModel>();
      library.setFilter(context.read<SettingsModel>().defaultShelf);
      library.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Library')),
      body: const Column(
        children: [
          ShelfFilter(),
          SizedBox(height: 8),
          Expanded(child: _LibraryBody()),
        ],
      ),
    );
  }
}

class _LibraryBody extends StatelessWidget {
  const _LibraryBody();

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryModel>();
    return switch (library.status) {
      ListStatus.loading => const LoadingView(),
      ListStatus.error => ErrorView(
        error: library.error ?? const BadResponseException('no error'),
        onRetry: library.load,
      ),
      ListStatus.empty when library.entries.isEmpty => EmptyView(
        icon: Icons.auto_stories_outlined,
        message: 'Your library is empty. Find a book to start.',
        actionLabel: 'Explore books',
        onAction: () => context.read<HomeTabs>().select(HomeTabs.explore),
      ),
      ListStatus.empty => EmptyView(
        icon: Icons.filter_alt_off_outlined,
        message: 'No books on this shelf.',
        actionLabel: 'Show all books',
        onAction: () => library.setFilter(null),
      ),
      ListStatus.data => Column(
        children: [
          // An honest offline view: the last loaded list and the last error.
          if (library.error case final error?)
            OfflineBanner(
              message:
                  'Showing the last loaded list. '
                  '${ErrorView.messageFor(error)}',
              onRetry: library.load,
            ),
          Expanded(child: EntryList(entries: library.visibleEntries)),
        ],
      ),
    };
  }
}
