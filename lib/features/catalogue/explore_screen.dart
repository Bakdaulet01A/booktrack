import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app/routes.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../auth/auth_model.dart';
import 'widgets/book_results.dart';
import 'widgets/search_field.dart';

/// Search the Open Library catalogue (fake in the skeleton).
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final sure = await ConfirmDialog.show(
      context,
      title: 'Sign out?',
      message: 'You will need to sign in again to see your library.',
      confirmLabel: 'Sign out',
    );
    if (!sure || !context.mounted) return;
    await context.read<AuthModel>().signOut();
    if (!context.mounted) return;
    await Navigator.pushNamedAndRemoveUntil(
      context,
      Routes.login,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _signOut(context),
          ),
        ],
      ),
      body: const Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SearchField(),
          ),
          Expanded(child: BookResults()),
        ],
      ),
    );
  }
}
