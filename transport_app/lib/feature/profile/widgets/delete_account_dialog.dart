import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../localization/profile_localizations.dart';
import 'profile_button.dart';
import 'profile_text_field.dart';

/// Centered destructive confirmation dialog matching `conform delete account.png`.
class DeleteAccountDialog extends StatefulWidget {
  final ProfileLocalizations strings;

  const DeleteAccountDialog({
    super.key,
    required this.strings,
  });

  static Future<String?> show(
    BuildContext context, {
    required ProfileLocalizations strings,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => DeleteAccountDialog(strings: strings),
    );
  }

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final TextEditingController _confirmController = TextEditingController();
  bool _isValid = false;

  @override
  void dispose() {
    _confirmController.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    final matches = value.trim() == 'delete';
    if (matches != _isValid) {
      setState(() => _isValid = matches);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;

    return Dialog(
      backgroundColor: AppColors.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
      ),
      child: SingleChildScrollView(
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
                    strings.tr('delete_account_confirm_title'),
                    style: AppTextStyles.subtitle.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.md),
            Text(
              strings.tr('delete_account_confirm_message'),
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: AppSizes.md),
            Text(
              strings.tr('type_delete_prompt'),
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: AppSizes.sm),
            ProfileTextField(
              controller: _confirmController,
              hintText: strings.tr('delete_keyword'),
              fillColor: AppColors.surfaceColor,
              onChanged: _onChanged,
            ),
            const SizedBox(height: AppSizes.lg),
            Row(
              children: [
                Expanded(
                  child: ProfileButton(
                    label: strings.tr('cancel'),
                    variant: ProfileButtonVariant.outlined,
                    height: 48,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: ProfileButton(
                    label: strings.tr('delete'),
                    variant: ProfileButtonVariant.destructive,
                    height: 48,
                    onPressed: _isValid
                        ? () => Navigator.of(context).pop('delete')
                        : null,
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
