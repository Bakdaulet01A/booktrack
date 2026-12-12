import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/error_view.dart';
import '../photo_source.dart';
import '../profile_model.dart';

/// Photo, name and e-mail, with loading and error states.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  Future<void> _changePhoto(BuildContext context) async {
    final profile = context.read<ProfileModel>();
    final messenger = ScaffoldMessenger.of(context);
    final origin = await showModalBottomSheet<PhotoOrigin>(
      context: context,
      builder: (context) => const _OriginSheet(),
    );
    if (origin == null) return;
    final result = await profile.changePhoto(origin);
    if (!context.mounted) return;
    switch (result) {
      case PhotoPicked():
        messenger.showSnackBar(const SnackBar(content: Text('Photo updated')));
      case PhotoCancelled():
        break;
      case PhotoDenied():
        messenger.showSnackBar(
          const SnackBar(content: Text('Camera permission was denied.')),
        );
      case PhotoBlocked():
        final open = await ConfirmDialog.show(
          context,
          title: 'Camera is blocked',
          message: 'Allow the camera for BookTrack in the system settings.',
          confirmLabel: 'Open settings',
        );
        if (open) await profile.openSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileModel>();
    final user = profile.user;
    final error = profile.error;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _Avatar(
              path: profile.photoPath,
              initials: user == null ? '?' : user.firstName.characters.first,
              busy: profile.isChangingPhoto,
              onTap: () => _changePhoto(context),
            ),
            const SizedBox(height: 12),
            if (user != null) ...[
              Text(user.fullName, style: text.titleLarge),
              Text(user.email, style: text.bodyMedium),
            ] else if (error != null) ...[
              Text(ErrorView.messageFor(error), textAlign: TextAlign.center),
              TextButton(onPressed: profile.load, child: const Text('Retry')),
            ] else
              const LinearProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.path,
    required this.initials,
    required this.busy,
    required this.onTap,
  });

  final String? path;
  final String initials;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final file = path;
    final fallback = Center(
      child: Text(initials, style: Theme.of(context).textTheme.headlineMedium),
    );
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: scheme.primaryContainer,
          child: ClipOval(
            child: SizedBox.square(
              dimension: 96,
              child: file == null
                  ? fallback
                  : Image.file(
                      File(file),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => fallback,
                    ),
            ),
          ),
        ),
        IconButton.filled(
          tooltip: 'Change photo',
          onPressed: busy ? null : onTap,
          icon: const Icon(Icons.photo_camera_outlined),
        ),
      ],
    );
  }
}

class _OriginSheet extends StatelessWidget {
  const _OriginSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Take a photo'),
            onTap: () => Navigator.pop(context, PhotoOrigin.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Choose from gallery'),
            onTap: () => Navigator.pop(context, PhotoOrigin.gallery),
          ),
        ],
      ),
    );
  }
}
