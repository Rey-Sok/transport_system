import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../data/models/support_info.dart';
import '../localization/profile_localizations.dart';
import '../widgets/profile_card.dart';

typedef ExternalUriLauncher = Future<bool> Function(Uri uri);

/// Help & Contact Us screen matching `Help me.png`.
class ContactUsPage extends StatelessWidget {
  final SupportInfo supportInfo;
  final ProfileLocalizations strings;
  final ExternalUriLauncher? onLaunchUri;

  const ContactUsPage({
    super.key,
    required this.supportInfo,
    required this.strings,
    this.onLaunchUri,
  });

  Future<void> _launch(BuildContext context, Uri uri) async {
    var launched = false;
    if (onLaunchUri != null) {
      launched = await onLaunchUri!(uri);
    }
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.tr('cannot_open_link'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isKm = strings.languageCode == 'km';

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
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: AppColors.textOnPrimary,
                      size: 30,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      strings.tr('contact_us_title'),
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
                      Icons.support_agent_rounded,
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
                decoration: const BoxDecoration(
                  color: AppColors.surfaceColor,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppSizes.radiusLarge + 4),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSizes.peddingY),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SupportChannelCard(
                        icon: Icons.phone_in_talk_outlined,
                        iconColor: AppColors.successColor,
                        iconBg: const Color(0xFFE8F5E9),
                        title: strings.tr('direct_call'),
                        value: supportInfo.phoneNumber,
                        valueColor: AppColors.successColor,
                        subtitle: strings.tr('daily_hours'),
                        actionLabel: strings.tr('call_now'),
                        actionColor: const Color(0xFF10B981),
                        onTap: () => _launch(
                          context,
                          Uri(
                            scheme: 'tel',
                            path: supportInfo.phoneNumber.replaceAll(' ', ''),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.md),
                      _SupportChannelCard(
                        icon: Icons.send_rounded,
                        iconColor: const Color(0xFF0EA5E9),
                        iconBg: const Color(0xFFE0F2FE),
                        title: 'Telegram',
                        value: supportInfo.telegramHandle,
                        valueColor: const Color(0xFF0EA5E9),
                        subtitle: strings.tr('fast_reply_24_7'),
                        actionLabel: strings.tr('send_message'),
                        actionColor: const Color(0xFF0EA5E9),
                        onTap: () => _launch(
                          context,
                          Uri.parse(supportInfo.telegramUrl),
                        ),
                      ),
                      const SizedBox(height: AppSizes.md),
                      _SupportChannelCard(
                        icon: Icons.chat_bubble_outline_rounded,
                        iconColor: const Color(0xFF2563EB),
                        iconBg: const Color(0xFFDBEAFE),
                        title: 'Facebook Messenger',
                        value: supportInfo.messengerName,
                        valueColor: AppColors.textColor,
                        subtitle: strings.tr('fast_reply_24_7'),
                        actionLabel: strings.tr('chat'),
                        actionColor: const Color(0xFF2563EB),
                        onTap: () => _launch(
                          context,
                          Uri.parse(supportInfo.messengerUrl),
                        ),
                      ),
                      const SizedBox(height: AppSizes.lg),
                      Text(
                        strings.tr('additional_info'),
                        style: AppTextStyles.label.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSizes.sm),
                      _InfoTileCard(
                        icon: Icons.access_time_rounded,
                        title: strings.tr('working_hours'),
                        body: isKm
                            ? supportInfo.workingHoursKm
                            : supportInfo.workingHoursEn,
                      ),
                      const SizedBox(height: AppSizes.sm + 4),
                      _InfoTileCard(
                        icon: Icons.location_on_outlined,
                        title: strings.tr('head_office'),
                        body: isKm
                            ? supportInfo.headOfficeKm
                            : supportInfo.headOfficeEn,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportChannelCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String value;
  final Color valueColor;
  final String subtitle;
  final String actionLabel;
  final Color actionColor;
  final VoidCallback onTap;

  const _SupportChannelCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.value,
    required this.valueColor,
    required this.subtitle,
    required this.actionLabel,
    required this.actionColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileCard(
      padding: const EdgeInsets.all(AppSizes.md),
      borderRadius: AppSizes.radiusMedium + 4,
      color: const Color(0xFFF8FAFC),
      border: Border.all(color: AppColors.borderColor),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.caption),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: valueColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyles.caption),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: actionColor,
              foregroundColor: AppColors.textOnPrimary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(
              actionLabel,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textOnPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTileCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _InfoTileCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileCard(
      padding: const EdgeInsets.all(AppSizes.md),
      borderRadius: AppSizes.radiusMedium + 4,
      color: const Color(0xFFF8FAFC),
      border: Border.all(color: AppColors.borderColor),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.timerBackground,
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
            ),
            child: Icon(icon, color: AppColors.primaryColor, size: 20),
          ),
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
                const SizedBox(height: 4),
                Text(
                  body,
                  style: AppTextStyles.caption.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
