import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/pedding.dart';
import '../models/home_location.dart';

class HomeLocationField extends StatelessWidget {
  final String label;
  final String hint;
  final IconData icon;
  final HomeLocation? location;
  final VoidCallback onTap;
  final bool hasError;

  const HomeLocationField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.location,
    required this.onTap,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final selectedLocation = location;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppPadding.md,
            vertical: 10,
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: hasError
                      ? const Color(0xFFFFF0F0)
                      : AppColors.iconBackground,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                ),
                child: Icon(
                  icon,
                  size: 22,
                  color: hasError
                      ? AppColors.errorColor
                      : AppColors.primaryColor,
                ),
              ),
              const SizedBox(width: AppPadding.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTextStyles.label),
                    const SizedBox(height: AppSizes.xs),
                    Text(
                      selectedLocation?.displayName ?? hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: selectedLocation == null
                            ? FontWeight.normal
                            : FontWeight.w600,
                        color: hasError
                            ? AppColors.errorColor
                            : selectedLocation == null
                                ? AppColors.textSecondary
                                : AppColors.textColor,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
