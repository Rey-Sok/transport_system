import 'package:flutter/material.dart';

class AppLoading {
  AppLoading._();

  static final ValueNotifier<bool> isLoading = ValueNotifier(false);

  static void show() => isLoading.value = true;
  static void hide() => isLoading.value = false;
}

class GlobalLoading extends StatelessWidget {
  final Widget child;
  const GlobalLoading({super.key, required this.child});

  static const Color _color = Color(0xFFDB6529);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        ValueListenableBuilder<bool>(
          valueListenable: AppLoading.isLoading,
          builder: (_, loading, __) {
            if (!loading) return const SizedBox.shrink();
            return const ModalBarrier(
              dismissible: false,
              color: Colors.black38,
            );
          },
        ),
        ValueListenableBuilder<bool>(
          valueListenable: AppLoading.isLoading,
          builder: (_, loading, __) {
            if (!loading) return const SizedBox.shrink();
            return const Center(
              child: CircularProgressIndicator(
                color: _color,
                strokeWidth: 4,
              ),
            );
          },
        ),
      ],
    );
  }
}