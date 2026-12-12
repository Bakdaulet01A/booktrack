import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app/routes.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../auth/auth_model.dart';
import 'profile_model.dart';
import 'widgets/profile_header.dart';
import 'widgets/settings_card.dart';

/// The user, the photo, settings, About and sign out.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProfileModel>().load();
    });
  }

  Future<void> _signOut() async {
    final sure = await ConfirmDialog.show(
      context,
      title: 'Sign out?',
      message: 'You will need to sign in again to see your library.',
      confirmLabel: 'Sign out',
    );
    if (!sure || !mounted) return;
    await context.read<AuthModel>().signOut();
    if (!mounted) return;
    await Navigator.pushNamedAndRemoveUntil(
      context,
      Routes.login,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const ProfileHeader(),
          const SizedBox(height: 16),
          const SettingsCard(),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('About BookTrack'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.pushNamed(context, Routes.about),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout_rounded),
                  title: const Text('Sign out'),
                  onTap: _signOut,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
