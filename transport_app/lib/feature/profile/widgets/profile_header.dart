import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../localization/profile_localizations.dart';

/// Top greeting header for [ProfilePage] matching `Profile Screan.png`.
///
/// The notification bell is decorative until a notification module is available.
class ProfileHeader extends StatelessWidget {
  final String displayName;
  final String? profileImage;

  const ProfileHeader({
    super.key,
    required this.displayName,
    this.profileImage,
  });

  @override
  Widget build(BuildContext context) {
    final strings = ProfileLocalizations(
      ProfileLocaleScope.maybeOf(context)?.locale ?? const Locale('km'),
    );

    final avatarImage = _resolveAvatarImage(profileImage);

    return Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primaryColor, width: 2.5),
              ),
              child: CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.iconBackground,
                backgroundImage: avatarImage,
                child: avatarImage == null
                    ? const Icon(
                        Icons.person_rounded,
                        color: AppColors.textSecondary,
                        size: 30,
                      )
                    : null,
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.backgroundColor,
                    width: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: AppSizes.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName.trim().isEmpty
                    ? '${strings.tr('profile_greeting')}!'
                    : '${strings.tr('profile_greeting')}, $displayName',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.heading3.copyWith(
                  color: AppColors.textOnPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                strings.tr('profile_subtitle'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textOnPrimary.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.textOnPrimary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.notifications_none_rounded,
            color: AppColors.textOnPrimary,
          ),
        ),
      ],
    );
  }

  static ImageProvider? _resolveAvatarImage(String? path) {
    if (path != null && path.isNotEmpty) {
      if (path.startsWith('http://') || path.startsWith('https://')) {
        return NetworkImage(path);
      }
      final file = File(path);
      if (file.existsSync()) {
        return FileImage(file);
      }
    }
    return null;
  }
}
