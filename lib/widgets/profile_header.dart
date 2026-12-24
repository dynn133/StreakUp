import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/user_profile.dart';
import 'edit_profile_dialog.dart';

/// Avatar, nama, username, umur, email, dan tombol untuk mengubahnya.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.user, required this.profile});

  final AppUser user;

  /// Null bila username dan umur belum diisi.
  final UserProfile? profile;

  /// Huruf pertama nama, dipakai sebagai pengganti foto.
  String get _initial {
    final name = user.name.trim();
    return name.isEmpty ? '?' : name.characters.first.toUpperCase();
  }

  Future<void> _editProfile(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) =>
          EditProfileDialog(currentName: user.name, currentProfile: profile),
    );
    if (saved != true) return;
    messenger.showSnackBar(const SnackBar(content: Text('Profil diperbarui')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final details = switch (profile) {
      final profile? => '@${profile.username} • ${profile.age} tahun',
      null => 'Username dan umur belum diisi',
    };

    return Row(
      children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: colors.primaryContainer,
          // Namanya sudah tertulis di sebelah, jadi tidak perlu dibacakan.
          child: ExcludeSemantics(
            child: Text(
              _initial,
              textScaler: TextScaler.noScaling,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: colors.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge,
              ),
              Text(
                details,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.primary,
                ),
              ),
              Text(user.email, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Ubah profil',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => _editProfile(context),
        ),
      ],
    );
  }
}
