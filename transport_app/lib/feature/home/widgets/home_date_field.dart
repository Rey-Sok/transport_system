import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/pedding.dart';
import '../localization/home_localizations.dart';

class HomeDateField extends StatelessWidget {
  final DateTime date;
  final VoidCallback onTap;
  final bool hasError;
  final HomeLocalizations strings;

  const HomeDateField({
    super.key,
    required this.date,
    required this.onTap,
    this.hasError = false,
    this.strings = const HomeLocalizations(Locale('km')),
  });

  String get _formattedDate {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: strings.tr('depart_date'),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
        child: Container(
          padding: const EdgeInsets.all(AppPadding.md),
          decoration: BoxDecoration(
            color: AppColors.iconBackground,
            border: Border.all(
              color: hasError ? AppColors.errorColor : AppColors.borderColor,
            ),
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 20,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Text(
                  _formattedDate,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
