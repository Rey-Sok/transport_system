import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/pedding.dart';
import '../localization/profile_localizations.dart';
import 'profile_button.dart';

/// Modal bottom sheet matching `switch language.png` / `switch language-1.png`.
class LanguageBottomSheet extends StatefulWidget {
  final String initialLanguageCode;

  const LanguageBottomSheet({
    super.key,
    required this.initialLanguageCode,
  });

  static Future<String?> show(
    BuildContext context, {
    required String currentLanguageCode,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surfaceColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusLarge),
        ),
      ),
      builder: (_) => LanguageBottomSheet(
        initialLanguageCode: currentLanguageCode,
      ),
    );
  }

  @override
  State<LanguageBottomSheet> createState() => _LanguageBottomSheetState();
}

class _LanguageBottomSheetState extends State<LanguageBottomSheet> {
  late String _selectedCode;

  @override
  void initState() {
    super.initState();
    _selectedCode = widget.initialLanguageCode;
  }

  @override
  Widget build(BuildContext context) {
    final strings = ProfileLocalizations(Locale(_selectedCode));

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.lg,
          AppSizes.sm,
          AppSizes.lg,
          AppSizes.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppSizes.md),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.timerBackground,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.language_rounded,
                    color: AppColors.primaryColor,
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.tr('change_language'),
                        style: AppTextStyles.subtitle.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        strings.tr('change_language_subtitle'),
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.md),
            const Divider(height: 1, color: AppColors.borderColor),
            const SizedBox(height: AppSizes.md),
            _LanguageOptionCard(
              flag: '🇰🇭',
              title: strings.tr('khmer_title'),
              codeBadge: 'KH',
              subtitle: strings.tr('khmer_subtitle'),
              selected: _selectedCode == 'km',
              onTap: () => setState(() => _selectedCode = 'km'),
            ),
            const SizedBox(height: AppPadding.md),
            _LanguageOptionCard(
              flag: '🇬🇧',
              title: strings.tr('english_title'),
              codeBadge: 'EN',
              subtitle: strings.tr('english_subtitle'),
              selected: _selectedCode == 'en',
              onTap: () => setState(() => _selectedCode = 'en'),
            ),
            const SizedBox(height: AppSizes.lg),
            ProfileButton(
              label: strings.tr('confirm'),
              trailingIcon: Icons.check_rounded,
              onPressed: () => Navigator.of(context).pop(_selectedCode),
            ),
            const SizedBox(height: AppSizes.sm),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                strings.tr('cancel'),
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  final String flag;
  final String title;
  final String codeBadge;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOptionCard({
    required this.flag,
    required this.title,
    required this.codeBadge,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      child: Container(
        padding: const EdgeInsets.all(AppSizes.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          border: Border.all(
            color: selected ? AppColors.primaryColor : AppColors.borderColor,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: AppSizes.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.timerBackground
                              : AppColors.iconBackground,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          codeBadge,
                          style: AppTextStyles.caption.copyWith(
                            color: selected
                                ? AppColors.primaryColor
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(
                      color: selected
                          ? AppColors.primaryColor
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? AppColors.primaryColor : AppColors.borderColor,
              size: 26,
            ),
          ],
        ),
      ),
    );
  }
}
