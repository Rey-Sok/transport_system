
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class FloatingBottomNav extends StatelessWidget {
  const FloatingBottomNav({super.key});

  static const items = [
    (Icons.home_outlined, Icons.home_rounded, 'ទំព័រដើម', '/home'),
    (
    Icons.calendar_today_outlined,
    Icons.calendar_today_rounded,
    'សំបុត្រ',
    '/booking',
    ),
    (
    Icons.person_outline_rounded,
    Icons.person_rounded,
    'គណនី',
    '/profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final currentRoute = ModalRoute.of(context)?.settings.name;

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: items.map((item) {
            final isActive = currentRoute == item.$4;

            final color = isActive
                ? AppColors.primaryColor
                : Colors.grey;

            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  if (!isActive) {
                    Navigator.pushReplacementNamed(
                      context,
                      item.$4,
                    );
                  }
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isActive ? item.$2 : item.$1,
                      color: color,
                      size: 26,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.$3,
                      style: TextStyle(
                        fontSize: 12,
                        color: color,
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
