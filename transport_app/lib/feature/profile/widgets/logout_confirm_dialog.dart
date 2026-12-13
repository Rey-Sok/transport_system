import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../localization/profile_localizations.dart';
import 'profile_button.dart';

/// Centered confirmation dialog matching `conform logout.png`.
class LogoutConfirmDialog extends StatelessWidget {
  final ProfileLocalizations strings;

  const LogoutConfirmDialog({
    super.key,
    required this.strings,
  });

  static Future<bool?> show(
    BuildContext context, {
    required ProfileLocalizations strings,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => LogoutConfirmDialog(strings: strings),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFDECEC),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.errorColor,
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: Text(
                    strings.tr('logout_confirm_title'),
                    style: AppTextStyles.subtitle.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.md),
            Text(
              strings.tr('logout_confirm_message'),
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            Row(
              children: [
                Expanded(
                  child: ProfileButton(
                    label: strings.tr('cancel'),
                    variant: ProfileButtonVariant.outlined,
                    height: 48,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: ProfileButton(
                    label: strings.tr('logout'),
                    variant: ProfileButtonVariant.destructive,
                    height: 48,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
