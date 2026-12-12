import 'package:flutter/material.dart';

import '../library_entry.dart';
import '../progress_rules.dart';
import 'shelf_filter.dart';

/// Want to read / Reading / Finished.
class StatusPicker extends StatelessWidget {
  const StatusPicker({
    super.key,
    required this.status,
    required this.onChanged,
  });

  final ReadingStatus status;
  final ValueChanged<ReadingStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<ReadingStatus>(
      segments: [
        for (final s in ReadingStatus.values)
          ButtonSegment(value: s, label: Text(ShelfFilter.label(s))),
      ],
      selected: {status},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}

/// Current and total pages; each message appears under its own field.
class PageFields extends StatelessWidget {
  const PageFields({
    super.key,
    required this.current,
    required this.total,
    required this.status,
  });

  final TextEditingController current;
  final TextEditingController total;
  final ReadingStatus status;

  @override
  Widget build(BuildContext context) {
    final currentField = TextFormField(
      controller: current,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(labelText: 'Current page'),
      validator: (text) => ProgressRules.currentPageError(
        text,
        totalText: total.text,
        status: status,
      ),
    );
    final totalField = TextFormField(
      controller: total,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(labelText: 'Total pages'),
      validator: ProgressRules.totalPagesError,
    );
    return Column(
      children: [currentField, const SizedBox(height: 16), totalField],
    );
  }
}

/// 1–5 stars or none, validated against the status.
class RatingField extends StatelessWidget {
  const RatingField({
    super.key,
    required this.initial,
    required this.status,
    required this.onChanged,
  });

  final int? initial;
  final ReadingStatus status;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return FormField<int?>(
      initialValue: initial,
      autovalidateMode: AutovalidateMode.always,
      validator: (value) => ProgressRules.ratingError(value, status),
      builder: (field) {
        void set(int? value) {
          field.didChange(value);
          onChanged(value);
        }

        final value = field.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Rating', style: Theme.of(context).textTheme.titleSmall),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    tooltip: '$star stars',
                    icon: Icon(
                      value != null && star <= value
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                    ),
                    onPressed: () => set(star),
                  ),
                TextButton(
                  onPressed: () => set(null),
                  child: const Text('None'),
                ),
              ],
            ),
            if (field.errorText case final error?)
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        );
      },
    );
  }
}

class NotesField extends StatelessWidget {
  const NotesField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: 4,
      maxLength: ProgressRules.maxNotes,
      decoration: const InputDecoration(
        labelText: 'Notes',
        alignLabelWithHint: true,
      ),
      validator: ProgressRules.notesError,
    );
  }
}
