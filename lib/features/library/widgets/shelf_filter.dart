import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../library_entry.dart';
import '../library_model.dart';

/// All / Want to read / Reading / Finished. Filters in the model.
class ShelfFilter extends StatelessWidget {
  const ShelfFilter({super.key});

  static String label(ReadingStatus? status) => switch (status) {
    null => 'All',
    ReadingStatus.want => 'Want to read',
    ReadingStatus.reading => 'Reading',
    ReadingStatus.finished => 'Finished',
  };

  @override
  Widget build(BuildContext context) {
    final filter = context.select<LibraryModel, ReadingStatus?>(
      (m) => m.filter,
    );
    final library = context.read<LibraryModel>();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final status in [null, ...ReadingStatus.values])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(label(status)),
                selected: filter == status,
                onSelected: (_) => library.setFilter(status),
              ),
            ),
        ],
      ),
    );
  }
}
