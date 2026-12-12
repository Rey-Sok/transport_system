import 'package:flutter/material.dart';
import 'package:cam_ride/feature/home/screens/welcome.dart';
import 'package:cam_ride/feature/auth/screens/login.dart';
import 'package:cam_ride/feature/auth/screens/register.dart';
import 'package:cam_ride/feature/auth/screens/forget_password.dart';

import '../core/widgets/app_alert.dart';
import '../feature/profile/screans/profile.dart';

import '../feature/ticket/screens/ticket.dart';


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: AppAlert.navigatorKey,
      title: 'CamRide App',
      debugShowCheckedModeBanner: false,
        initialRoute: '/home',
        routes: {
          '/home': (context) => const WelcomePage(),
          '/login': (context) => const LoginPage(),
          '/register': (context) => const RegisterPage(),
          '/forget-password': (context) => const ForgetPassword(),
          '/booking': (context) => const TicketPage(),
          '/profile': (context) => const ProfilePage(),
        },
      home: const WelcomePage()
    );
  }
}
