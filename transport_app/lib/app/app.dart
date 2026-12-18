import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';

import 'package:cam_ride/feature/auth/screens/login.dart';
import 'package:cam_ride/feature/auth/screens/register.dart';
import 'package:cam_ride/feature/auth/screens/forget_password.dart';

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
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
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
