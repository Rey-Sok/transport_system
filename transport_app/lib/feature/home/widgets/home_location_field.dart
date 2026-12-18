import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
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
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 28, color: AppColors.textSecondary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTextStyles.label),
                    const SizedBox(height: 4),
                    Text(
                      selectedLocation?.displayName ?? hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: selectedLocation == null
                            ? FontWeight.normal
                            : FontWeight.w600,
                        color: hasError ? AppColors.errorColor : null,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
