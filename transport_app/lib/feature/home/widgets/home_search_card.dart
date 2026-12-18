import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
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
  final VoidCallback onDateTap;
  final VoidCallback onSearch;

  const HomeSearchCard({
    super.key,
    required this.origin,
    required this.destination,
    required this.departureDate,
    required this.isSearching,
    required this.errorMessage,
    required this.onOriginTap,
    required this.onDestinationTap,
    required this.onDateTap,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(AppSizes.lg),
      ),
      child: Column(
        children: [
          HomeLocationField(
            label: 'Origin',
            hint: 'Select departure location',
            icon: Icons.location_on_outlined,
            location: origin,
            onTap: onOriginTap,
            hasError: errorMessage?.contains('origin') == true,
          ),
          const Divider(height: 1, color: AppColors.borderColor),
          HomeLocationField(
            label: 'Destination',
            hint: 'Select destination',
            icon: Icons.flag_outlined,
            location: destination,
            onTap: onDestinationTap,
            hasError: errorMessage?.contains('destination') == true,
          ),
          const Divider(height: 1, color: AppColors.borderColor),
          const SizedBox(height: AppSizes.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Departure date', style: AppTextStyles.label),
              const SizedBox(height: AppSizes.sm),
              HomeDateField(
                date: departureDate,
                onTap: onDateTap,
                hasError: errorMessage?.contains('date') == true,
              ),
            ],
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: AppSizes.md),
            Row(
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 18,
                  color: AppColors.errorColor,
                ),
                const SizedBox(width: 8),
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
          ],
          const SizedBox(height: AppSizes.md),
          SizedBox(
            width: double.infinity,
            height: 54,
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
                  : const Icon(Icons.search, size: 22),
              label: Text(
                isSearching ? 'Searching...' : 'Search',
                style: AppTextStyles.button,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: AppColors.textOnPrimary,
                disabledBackgroundColor: AppColors.primaryColor,
                disabledForegroundColor: AppColors.textOnPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.md),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
