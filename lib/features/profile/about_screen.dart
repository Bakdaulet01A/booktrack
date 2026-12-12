import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

/// Version, mode, environment and hosts (F17), and the licences.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version = info == null
              ? '…'
              : '${info.version} (${info.buildNumber})';
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              const ListTile(
                leading: Icon(Icons.menu_book_rounded, size: 40),
                title: Text('BookTrack'),
                subtitle: Text('Find books, keep a library, track reading.'),
              ),
              Card(
                child: Column(
                  children: [
                    _Row('Version', version),
                    const _Row(
                      'Mode',
                      Env.useFakes ? 'fake data' : 'real APIs',
                    ),
                    _Row('Build', Env.buildMode),
                    _Row('Environment', Env.environment),
                    const _Row('Catalogue host', Env.catalogueHost),
                    const _Row('Library host', '${Env.host}${Env.basePath}'),
                    const _Row('Auth host', Env.authHost),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => showLicensePage(
                  context: context,
                  applicationName: 'BookTrack',
                  applicationVersion: info?.version,
                ),
                icon: const Icon(Icons.description_outlined),
                label: const Text('Open-source licences'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      title: Text(label),
      subtitle: SelectableText(value),
    );
  }
}
