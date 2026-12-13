import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

/// Profile-scoped rounded surface card with proper Material ripple clipping.
class ProfileCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final Color color;
  final Border? border;

  const ProfileCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = AppSizes.radiusLarge,
    this.color = AppColors.surfaceColor,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    return Material(
      color: color,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: border,
        ),
        child: child,
      ),
    );
  }
}
