import 'dart:async';
import 'package:flutter/material.dart';

enum AlertType { success, error, warning }

class AppAlert {
  AppAlert._();

  static final GlobalKey<NavigatorState> navigatorKey =
  GlobalKey<NavigatorState>();

  static OverlayEntry? _entry;
  static Timer? _timer;

  static void success(String message, {String title = 'Success!'}) =>
      _show(AlertType.success, title, message);

  static void error(String message, {String title = 'Error!'}) =>
      _show(AlertType.error, title, message);

  static void warning(String message, {String title = 'Warning!'}) =>
      _show(AlertType.warning, title, message);

  static void _show(
      AlertType type,
      String title,
      String message, {
        Duration duration = const Duration(seconds: 1),
      }) {
    final overlay = navigatorKey.currentState?.overlay;
    if (overlay == null) return;

    _remove();

    _entry = OverlayEntry(
      builder: (_) => Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Material(
              color: Colors.transparent,
              child: _AlertBox(type: type, title: title, message: message),
            ),
          ),
        ),
      ),
    );

    overlay.insert(_entry!);
    _timer = Timer(duration, _remove);
  }

  static void _remove() {
    _timer?.cancel();
    _timer = null;
    _entry?.remove();
    _entry = null;
  }
}

class _AlertBox extends StatelessWidget {
  final AlertType type;
  final String title;
  final String message;

  const _AlertBox({
    required this.type,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final s = _style(type);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: s.background,
        border: Border.all(color: s.border, width: 1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Icon(s.icon, color: s.iconColor, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$title ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: message),
                ],
              ),
              style: TextStyle(color: s.text, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  _AlertStyle _style(AlertType type) {
    switch (type) {
      case AlertType.success:
        return const _AlertStyle(
          background: Color(0xFFE8FBEA),
          border: Color(0xFF7DBE86),
          text: Color(0xFF2E7D32),
          iconColor: Color(0xFF2E7D32),
          icon: Icons.check_circle,
        );
      case AlertType.error:
        return const _AlertStyle(
          background: Color(0xFFFBE4E6),
          border: Color(0xFFB5646C),
          text: Color(0xFF7A1010),
          iconColor: Color(0xFF8B1A1A),
          icon: Icons.report,
        );
      case AlertType.warning:
        return const _AlertStyle(
          background: Color(0xFFFDF2E4),
          border: Color(0xFFC08A55),
          text: Color(0xFF6B3A10),
          iconColor: Color(0xFFA8641F),
          icon: Icons.warning,
        );
    }
  }
}

class _AlertStyle {
  final Color background;
  final Color border;
  final Color text;
  final Color iconColor;
  final IconData icon;

  const _AlertStyle({
    required this.background,
    required this.border,
    required this.text,
    required this.iconColor,
    required this.icon,
  });
}