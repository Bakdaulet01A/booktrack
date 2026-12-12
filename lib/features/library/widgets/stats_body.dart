import 'package:flutter/material.dart';

import '../library_entry.dart';
import '../library_stats.dart';
import 'shelf_filter.dart';

/// Number cards (two columns on phones, four from 600 px), shelves,
/// progress and top subjects.
class StatsBody extends StatelessWidget {
  const StatsBody({
    super.key,
    required this.stats,
    required this.missingBooks,
    required this.onRefresh,
  });

  final LibraryStats stats;
  final int missingBooks;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _StatCard(label: 'Books', value: '${stats.total}'),
      _StatCard(label: 'Pages read', value: '${stats.pagesRead}'),
      _StatCard(
        label: 'Reading now',
        value: '${stats.byStatus[ReadingStatus.reading] ?? 0}',
      ),
      _StatCard(
        label: 'Finished this month',
        value: '${stats.finishedThisMonth}',
      ),
    ];
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 600 ? 4 : 2;
              final width =
                  (constraints.maxWidth - 8 * (columns - 1)) / columns;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final card in cards) SizedBox(width: width, child: card),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          _ShelvesCard(stats: stats),
          const SizedBox(height: 16),
          _SubjectsCard(stats: stats, missingBooks: missingBooks),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: text.headlineMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            Text(label, style: text.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _ShelvesCard extends StatelessWidget {
  const _ShelvesCard({required this.stats});

  final LibraryStats stats;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final percent = (stats.averageProgress * 100).round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Shelves', style: text.titleMedium),
            const SizedBox(height: 8),
            for (final status in ReadingStatus.values) ...[
              Text(
                '${ShelfFilter.label(status)}: ${stats.byStatus[status] ?? 0}',
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: stats.total == 0
                    ? 0
                    : (stats.byStatus[status] ?? 0) / stats.total,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 10),
            ],
            Text('Average progress of books being read: $percent %'),
            Text('Known pages in the library: ${stats.pagesPlanned}'),
          ],
        ),
      ),
    );
  }
}

class _SubjectsCard extends StatelessWidget {
  const _SubjectsCard({required this.stats, required this.missingBooks});

  final LibraryStats stats;
  final int missingBooks;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top subjects',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (stats.topSubjects.isEmpty)
              const Text('The catalogue lists no subjects for these books.'),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in stats.topSubjects)
                  Chip(label: Text('${s.subject} · ${s.count}')),
              ],
            ),
            if (missingBooks > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '$missingBooks book(s) not found in the catalogue.',
                ),
              ),
          ],
        ),
      ),
    );
  }
}
