import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/pedding.dart';
import '../localization/home_localizations.dart';
import '../models/home_location.dart';
import 'home_date_field.dart';
import 'home_location_field.dart';

class HomeSearchCard extends StatelessWidget {
  final HomeLocation? origin;
  final HomeLocation? destination;
  final DateTime departureDate;
  final bool isSearching;
  final String? errorMessage;
  final VoidCallback onOriginTap;
  final VoidCallback onDestinationTap;
  final VoidCallback? onSwap;
  final VoidCallback onDateTap;
  final VoidCallback onSearch;
  final HomeLocalizations strings;

  const HomeSearchCard({
    super.key,
    required this.origin,
    required this.destination,
    required this.departureDate,
    required this.isSearching,
    required this.errorMessage,
    required this.onOriginTap,
    required this.onDestinationTap,
    this.onSwap,
    required this.onDateTap,
    required this.onSearch,
    this.strings = const HomeLocalizations(Locale('km')),
  });

  @override
  Widget build(BuildContext context) {
    final lowerError = errorMessage?.toLowerCase();
    final originError = lowerError?.contains('origin') == true;
    final destinationError = lowerError?.contains('destination') == true;
    final dateError = lowerError?.contains('date') == true;
    final canSwap = onSwap != null && (origin != null || destination != null);
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(AppSizes.lg),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 2),
          Stack(
            alignment: Alignment.centerRight,
            children: [
              Column(
                children: [
                  HomeLocationField(
                    label: strings.tr('origin_label'),
                    hint: strings.tr('origin_hint'),
                    icon: Icons.my_location_rounded,
                    location: origin,
                    onTap: onOriginTap,
                    hasError: originError,
                  ),
                  const Divider(
                    height: 1,
                    indent: 62,
                    endIndent: 52,
                    color: AppColors.borderColor,
                  ),
                  HomeLocationField(
                    label: strings.tr('destination_label'),
                    hint: strings.tr('destination_hint'),
                    icon: Icons.location_on_outlined,
                    location: destination,
                    onTap: onDestinationTap,
                    hasError: destinationError,
                  ),
                ],
              ),
              if (canSwap)
                Positioned(
                  right: 8,
                  child: Material(
                    color: AppColors.surfaceColor,
                    shape: const CircleBorder(
                      side: BorderSide(color: AppColors.borderColor),
                    ),
                    elevation: 1,
                    child: InkWell(
                      onTap: onSwap,
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 36,
                        height: 36,
                        child: Icon(
                          Icons.swap_vert_rounded,
                          color: AppColors.primaryColor,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(strings.tr('depart_date'), style: AppTextStyles.label),
                    const SizedBox(height: AppSizes.sm),
                    HomeDateField(
                      date: departureDate,
                      onTap: onDateTap,
                      hasError: dateError,
                      strings: strings,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: AppSizes.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppPadding.md,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4F4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 18,
                    color: AppColors.errorColor,
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: Text(
                      errorMessage!,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.errorColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSizes.md),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: isSearching ? null : onSearch,
              icon: isSearching
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.textOnPrimary,
                      ),
                    )
                  : const Icon(Icons.search_rounded, size: 22),
              label: Text(
                isSearching ? strings.tr('searching') : strings.tr('search'),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: AppColors.textOnPrimary,
                disabledBackgroundColor: AppColors.primaryColor,
                disabledForegroundColor: AppColors.textOnPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
