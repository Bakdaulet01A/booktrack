import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../library/library_entry.dart';
import '../../library/widgets/shelf_filter.dart';
import '../settings_model.dart';

/// Appearance and the shelf My Library opens with; saved in prefs.
class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Appearance', style: text.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<Appearance>(
              segments: const [
                ButtonSegment(value: Appearance.system, label: Text('System')),
                ButtonSegment(value: Appearance.light, label: Text('Light')),
                ButtonSegment(value: Appearance.dark, label: Text('Dark')),
              ],
              selected: {settings.appearance},
              onSelectionChanged: (s) => settings.setAppearance(s.first),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<ReadingStatus?>(
              initialValue: settings.defaultShelf,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'My Library opens on',
              ),
              items: [
                for (final status in [null, ...ReadingStatus.values])
                  DropdownMenuItem(
                    value: status,
                    child: Text(ShelfFilter.label(status)),
                  ),
              ],
              onChanged: settings.setDefaultShelf,
            ),
          ],
        ),
      ),
    );
  }
}
