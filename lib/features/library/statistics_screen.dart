import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/app/home_tabs.dart';
import '../../core/list_status.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'stats_model.dart';
import 'widgets/stats_body.dart';

/// Books, pages and progress, joined with the catalogue (F5).
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<StatsModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<StatsModel>();
    final stats = model.stats;
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: switch (model.status) {
        ListStatus.loading => const LoadingView(),
        ListStatus.error => ErrorView(
          error: model.error ?? const BadResponseException('no error'),
          onRetry: model.load,
        ),
        ListStatus.empty => EmptyView(
          icon: Icons.insights_outlined,
          message: 'Add books to your library to see statistics.',
          actionLabel: 'Explore books',
          onAction: () => context.read<HomeTabs>().select(HomeTabs.explore),
        ),
        ListStatus.data when stats != null => StatsBody(
          stats: stats,
          missingBooks: model.missingBooks,
          onRefresh: model.load,
        ),
        ListStatus.data => const LoadingView(),
      },
    );
  }
}
