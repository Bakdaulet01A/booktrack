import 'package:flutter/material.dart';

/// A scrollable list laid out in [columns] columns. Each row is as tall as
/// its tallest item, so it never overflows with a large system font
/// (unlike a grid with a fixed row height).
class ColumnList extends StatelessWidget {
  const ColumnList({
    super.key,
    required this.columns,
    required this.itemCount,
    required this.itemBuilder,
    this.padding = EdgeInsets.zero,
    this.footer,
  });

  final int columns;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final EdgeInsets padding;

  /// A full-width last row, such as a "loading more" spinner.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final rows = (itemCount / columns).ceil();
    final extra = footer;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: padding,
      itemCount: rows + (extra == null ? 0 : 1),
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, row) {
        if (row == rows && extra != null) return extra;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var column = 0; column < columns; column++) ...[
              if (column > 0) const SizedBox(width: 8),
              Expanded(
                child: row * columns + column < itemCount
                    ? itemBuilder(context, row * columns + column)
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        );
      },
    );
  }
}
