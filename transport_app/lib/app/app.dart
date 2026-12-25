import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';

import 'package:cam_ride/feature/auth/screens/login.dart';
import 'package:cam_ride/feature/auth/screens/register.dart';
import 'package:cam_ride/feature/auth/screens/forget_password.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_sizes.dart';
import '../core/constants/app_text_styles.dart';
import '../core/widgets/app_alert.dart';
import '../core/widgets/app_loading.dart';
import '../feature/profile/screens/profile_page.dart';
import '../feature/ticket/screens/ticket.dart';
import '../feature/home/screens/home_page.dart';

class AppNavigationPage extends StatefulWidget {
  final int initialIndex;

  const AppNavigationPage({super.key, this.initialIndex = 0});

  @override
  State<AppNavigationPage> createState() => _AppNavigationPageState();
}

class _AppNavigationPageState extends State<AppNavigationPage> {
  late int _selectedIndex;

  final List<Widget> _screens = const [
    HomePage(),
    TicketPage(showBottomNavigationBar: false),
    ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.peddingY,
            AppSizes.sm,
            AppSizes.peddingY,
            AppSizes.md,
          ),
          child: Container(
            height: 66,
            decoration: BoxDecoration(
              color: AppColors.surfaceColor,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                _BottomNavItem(
                  icon: Icons.home_rounded,
                  inactiveIcon: Icons.home_outlined,
                  label: 'ទំព័រដើម',
                  selected: _selectedIndex == 0,
                  onTap: () => setState(() => _selectedIndex = 0),
                ),
                _BottomNavItem(
                  icon: Icons.calendar_month_rounded,
                  inactiveIcon: Icons.calendar_month_outlined,
                  label: 'សំបុត្រ',
                  selected: _selectedIndex == 1,
                  onTap: () => setState(() => _selectedIndex = 1),
                ),
                _BottomNavItem(
                  icon: Icons.person_rounded,
                  inactiveIcon: Icons.person_outline_rounded,
                  label: 'គណនី',
                  selected: _selectedIndex == 2,
                  onTap: () => setState(() => _selectedIndex = 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final IconData inactiveIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.inactiveIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primaryColor : AppColors.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? icon : inactiveIcon, color: color, size: 24),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: AppAlert.navigatorKey,
      title: 'CamRide App',
      debugShowCheckedModeBanner: false,

      locale: DevicePreview.locale(context),
      builder: (context, child) {
        return DevicePreview.appBuilder(
          context,
          GlobalLoading(child: child ?? const SizedBox.shrink()),
        );
      },

      initialRoute: '/login',

      routes: {
        '/home': (context) => const AppNavigationPage(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/forget-password': (context) => const ForgetPassword(),
        '/booking': (context) => const AppNavigationPage(initialIndex: 1),
        '/profile': (context) => const AppNavigationPage(initialIndex: 2),
      },
    );
  }
}
