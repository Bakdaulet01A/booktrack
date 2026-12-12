import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/column_list.dart';
import '../library_entry.dart';
import '../library_model.dart';
import 'entry_tile.dart';

/// A list on phones, two or more columns from 600 px (F6).
class EntryList extends StatelessWidget {
  const EntryList({super.key, required this.entries});

  final List<LibraryEntry> entries;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: context.read<LibraryModel>().load,
      child: LayoutBuilder(
        builder: (context, constraints) => ColumnList(
          columns: constraints.maxWidth < 600
              ? 1
              : (constraints.maxWidth ~/ 400).clamp(2, 3),
          itemCount: entries.length,
          itemBuilder: (_, i) => EntryTile(entry: entries[i]),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        ),
      ),
    );
  }
}
