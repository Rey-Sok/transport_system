import 'package:flutter/material.dart';
import 'package:cam_ride/feature/home/screens/welcome.dart';

import '../feature/home/screens/home_page.dart';
import '../feature/profile/screans/profile.dart';

import '../feature/ticket/screens/ticket.dart';


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CamRide App',
      debugShowCheckedModeBanner: false,
        initialRoute: '/home',
        routes: {
          '/home': (context) => const HomePage(),
          '/booking': (context) => const TicketPage(),
          '/profile': (context) => const ProfilePage(),
        },
      home: const WelcomePage()
    );
  }
}
