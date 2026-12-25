import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cam_ride/feature/home/localization/home_localizations.dart';

void main() {
  group('HomeLocalizations & HomeLocaleController', () {
    test('en and km maps have identical keys', () {
      expect(HomeLocalizations.hasSameKeys(), isTrue);
    });

    test('switches between km and en and persists to SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final controller = HomeLocaleController();
      expect(controller.languageCode, 'km');
      expect(controller.strings.tr('search'), 'ស្វែងរក');

      controller.setLocale(const Locale('en'));
      expect(controller.languageCode, 'en');
      expect(controller.strings.tr('search'), 'Search');

      // Allow async SharedPreferences write to complete
      await Future<void>.delayed(Duration.zero);

      final reloaded = HomeLocaleController();
      await reloaded.loadSavedLocale();
      expect(reloaded.languageCode, 'en');
    });
  });
}
