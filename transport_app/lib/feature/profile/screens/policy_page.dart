import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/pedding.dart';
import '../data/models/support_info.dart';
import '../localization/profile_localizations.dart';
import '../widgets/profile_button.dart';
import '../widgets/profile_card.dart';
import 'contact_us_page.dart';

/// Terms & Policy screen matching `Policy.png`.
class PolicyPage extends StatelessWidget {
  final ProfileLocalizations strings;
  final SupportInfo supportInfo;
  final ExternalUriLauncher? onLaunchUri;

  const PolicyPage({
    super.key,
    required this.strings,
    required this.supportInfo,
    this.onLaunchUri,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.peddingY,
                vertical: AppSizes.md,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.chevron_left_rounded,
                        color: AppColors.textOnPrimary,
                        size: 30,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      strings.tr('terms_policy_title'),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.subtitle.copyWith(
                        color: AppColors.textOnPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.textOnPrimary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.textOnPrimary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(
                  horizontal: AppSizes.md,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceColor,
                  borderRadius: BorderRadius.circular(AppSizes.lg),
                ),
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSizes.peddingY),
                  child: Column(
                    children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  strings.tr('service_agreement'),
                                  style: AppTextStyles.label.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: AppSizes.xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F5E9),
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radiusSmall,
                                    ),
                                  ),
                                  child: Text(
                                    strings.tr('official_validity'),
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.successColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSizes.md),
                            _PolicyCard(
                              number: '1',
                              title: strings.tr('policy_section_1_title'),
                              body: strings.tr('policy_section_1_body'),
                            ),
                            const SizedBox(height: AppPadding.md),
                            _PolicyCard(
                              number: '2',
                              title: strings.tr('policy_section_2_title'),
                              body: strings.tr('policy_section_2_body'),
                            ),
                            const SizedBox(height: AppPadding.md),
                            _PolicyCard(
                              number: '3',
                              title: strings.tr('policy_section_3_title'),
                              body: strings.tr('policy_section_3_body'),
                            ),
                            const SizedBox(height: AppPadding.md),
                            _PolicyChecklistCard(
                              number: '4',
                              title: strings.tr('policy_section_4_title'),
                              items: [
                                strings.tr('policy_section_4_item_1'),
                                strings.tr('policy_section_4_item_2'),
                                strings.tr('policy_section_4_item_3'),
                              ],
                            ),
                            const SizedBox(height: AppPadding.md),
                            _PolicyCard(
                              number: '5',
                              title: strings.tr('policy_section_5_title'),
                              body: strings.tr('policy_section_5_body'),
                            ),
                            const SizedBox(height: AppSizes.md),
                            Container(
                              padding: const EdgeInsets.all(AppSizes.md),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusMedium,
                                ),
                                border: Border.all(
                                  color: const Color(0xFFDBEAFE),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    color: Color(0xFF2563EB),
                                    size: 20,
                                  ),
                                  const SizedBox(width: AppSizes.sm),
                                  Expanded(
                                    child: Wrap(
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          '${strings.tr('policy_help_prompt')} ',
                                          style: AppTextStyles.caption.copyWith(
                                            color: AppColors.textColor,
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) => ContactUsPage(
                                                  supportInfo: supportInfo,
                                                  strings: strings,
                                                  onLaunchUri: onLaunchUri,
                                                ),
                                              ),
                                            );
                                          },
                                          child: Text(
                                            strings.tr('help_center'),
                                            style:
                                                AppTextStyles.caption.copyWith(
                                              color: AppColors.primaryColor,
                                              fontWeight: FontWeight.w600,
                                              decoration:
                                                  TextDecoration.underline,
                                              decorationColor:
                                                  AppColors.primaryColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.md,
                  AppSizes.md,
                  AppSizes.md,
                  AppSizes.md,
                ),
                child: ProfileButton(
                  label: strings.tr('accept_and_agree'),
                  trailingIcon: Icons.check_rounded,
                  borderRadius: AppSizes.md,
                  hasShadow: true,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  final String number;
  final String title;
  final String body;

  const _PolicyCard({
    required this.number,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileCard(
      padding: const EdgeInsets.all(AppSizes.md),
      borderRadius: AppSizes.md,
      color: const Color(0xFFF8FAFC),
      border: Border.all(color: AppColors.borderColor),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _NumberBadge(number: number),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicyChecklistCard extends StatelessWidget {
  final String number;
  final String title;
  final List<String> items;

  const _PolicyChecklistCard({
    required this.number,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileCard(
      padding: const EdgeInsets.all(AppSizes.md),
      borderRadius: AppSizes.md,
      color: const Color(0xFFF8FAFC),
      border: Border.all(color: AppColors.borderColor),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _NumberBadge(number: number),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < items.length; i++) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_rounded,
                        color: AppColors.successColor,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          items[i],
                          style: AppTextStyles.caption.copyWith(height: 1.4),
                        ),
                      ),
                    ],
                  ),
                  if (i < items.length - 1) const SizedBox(height: 4),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberBadge extends StatelessWidget {
  final String number;

  const _NumberBadge({required this.number});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.timerBackground,
        shape: BoxShape.circle,
      ),
      child: Text(
        number,
        style: AppTextStyles.caption.copyWith(
          color: AppColors.primaryColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
