import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';

enum ProfileButtonVariant { primary, outlined, destructive }

/// Profile-scoped action button matching CamRide primary/outlined/destructive styles.
class ProfileButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;
  final bool isLoading;
  final ProfileButtonVariant variant;
  final double height;
  final double borderRadius;
  final bool hasShadow;

  const ProfileButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.isLoading = false,
    this.variant = ProfileButtonVariant.primary,
    this.height = 54,
    this.borderRadius = AppSizes.radiusMedium,
    this.hasShadow = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;

    if (variant == ProfileButtonVariant.outlined) {
      return SizedBox(
        width: double.infinity,
        height: height,
        child: OutlinedButton(
          onPressed: effectiveOnPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textColor,
            side: const BorderSide(color: AppColors.borderColor),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
          ),
          child: _buildContent(AppColors.textColor),
        ),
      );
    }

    final bgColor = variant == ProfileButtonVariant.destructive
        ? AppColors.errorColor
        : AppColors.primaryColor;

    return Container(
      width: double.infinity,
      height: height,
      decoration: hasShadow && effectiveOnPressed != null
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              boxShadow: [
                BoxShadow(
                  color: bgColor.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            )
          : null,
      child: ElevatedButton(
        onPressed: effectiveOnPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          disabledBackgroundColor: bgColor.withValues(alpha: 0.45),
          foregroundColor: AppColors.textOnPrimary,
          disabledForegroundColor: AppColors.textOnPrimary.withValues(alpha: 0.7),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: _buildContent(AppColors.textOnPrimary),
      ),
    );
  }

  Widget _buildContent(Color foregroundColor) {
    if (isLoading) {
      return SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.button.copyWith(color: foregroundColor),
          ),
        ),
        if (trailingIcon != null) ...[
          const SizedBox(width: AppSizes.sm),
          Icon(trailingIcon, size: 20),
        ],
      ],
    );
  }
}
