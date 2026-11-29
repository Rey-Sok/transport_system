import 'package:cam_ride/core/widgets/floating_bottom_nav.dart';
import 'package:flutter/material.dart';

class TicketPage extends StatefulWidget {
  const TicketPage({super.key});

  @override
  State<TicketPage> createState() => _TicketPageState();
}

class _TicketPageState extends State<TicketPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text("Tick List History Page"),
      ),
      bottomNavigationBar: FloatingBottomNav(),
    );
  }
}
