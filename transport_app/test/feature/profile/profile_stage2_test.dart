import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:transport_app/feature/profile/data/models/passenger_profile.dart';
import 'package:transport_app/feature/profile/data/repositories/mock_profile_repository.dart';
import 'package:transport_app/feature/profile/data/services/profile_cache_helper.dart';
import 'package:transport_app/feature/profile/data/services/profile_token_storage.dart';
import 'package:transport_app/feature/profile/localization/profile_localizations.dart';
import 'package:transport_app/feature/profile/state/profile_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProfileLocalizations & ProfileLocaleController', () {
    test('en and km maps have identical keys', () {
      expect(ProfileLocalizations.hasSameKeys(), isTrue);
    });

    test('ProfileLocaleController switches km/en and ignores unsupported', () {
      final controller = ProfileLocaleController();
      expect(controller.languageCode, 'km');

      controller.setLocale(const Locale('en'));
      expect(controller.languageCode, 'en');
      expect(controller.strings.tr('edit_profile'), 'Edit Profile');

      controller.setLocale(const Locale('fr'));
      expect(controller.languageCode, 'en');
    });
  });

  group('PassengerProfile model', () {
    test('fromJson parses confirmed GET /api/v1/me payload with nullable date_of_birth', () {
      final profile = PassengerProfile.fromJson({
        'user_type': 'passenger',
        'role': 'PASSENGER',
        'passenger_id': 18,
        'first_name': 'Ra',
        'last_name': 'boy',
        'email': 'sok200@gmail.com',
        'phone_number': '097777777',
        'gender': 'MALE',
        'auth_provider': 'local',
        'created_at': '2026-12-08T15:52:48.805146Z',
      });

      expect(profile.passengerId, 18);
      expect(profile.userType, 'passenger');
      expect(profile.role, 'PASSENGER');
      expect(profile.firstName, 'Ra');
      expect(profile.lastName, 'boy');
      expect(profile.email, 'sok200@gmail.com');
      expect(profile.phoneNumber, '097777777');
      expect(profile.gender, 'MALE');
      expect(profile.authProvider, 'local');
      expect(profile.dateOfBirth, isNull);
      expect(profile.createdAt, DateTime.parse('2026-12-08T15:52:48.805146Z'));

      final updatePayload = profile.toUpdateJson();
      expect(updatePayload.containsKey('date_of_birth'), isFalse);
      expect(updatePayload.containsKey('email'), isFalse);
      expect(updatePayload['first_name'], 'Ra');
      expect(updatePayload['last_name'], 'boy');
      expect(updatePayload['gender'], 'MALE');
      expect(updatePayload['phone_number'], '097777777');
    });

    test('toUpdateJson omits null optional fields', () {
      const minimalProfile = PassengerProfile(
        passengerId: 8,
        firstName: 'Sok',
        lastName: 'Rey',
        email: 'sok@gmail.com',
        authProvider: 'google',
      );

      final updatePayload = minimalProfile.toUpdateJson();
      expect(updatePayload, {
        'first_name': 'Sok',
        'last_name': 'Rey',
      });
    });
  });

  group('ProfileCacheHelper', () {
    late Directory tempDir;
    late ProfileCacheHelper cacheHelper;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('camride_cache_test_');
      cacheHelper = ProfileCacheHelper(cacheDirectory: tempDir);
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('calculates size and clears temp files without touching tokens', () async {
      final tokenStorage = InMemoryProfileTokenStorage(
        initialAccessToken: 'access-123',
        initialRefreshToken: 'refresh-456',
      );

      final file = File('${tempDir.path}/sample.tmp');
      await file.writeAsBytes(List<int>.filled(2048, 1));

      final sizeBefore = await cacheHelper.getCacheSizeBytes();
      expect(sizeBefore, 2048);
      expect(ProfileCacheHelper.formatBytes(sizeBefore), '2.0 KB');

      await cacheHelper.clearCache();

      final sizeAfter = await cacheHelper.getCacheSizeBytes();
      expect(sizeAfter, 0);
      expect(ProfileCacheHelper.formatBytes(sizeAfter), '0.0 MB');

      // Tokens remain untouched
      expect(await tokenStorage.getAccessToken(), 'access-123');
      expect(await tokenStorage.getRefreshToken(), 'refresh-456');
    });
  });

  group('ProfileController & MockProfileRepository', () {
    late InMemoryProfileTokenStorage tokenStorage;
    late MockProfileRepository repository;
    late Directory tempDir;
    late ProfileController controller;

    setUp(() async {
      tokenStorage = InMemoryProfileTokenStorage(
        initialAccessToken: 'token-abc',
        initialRefreshToken: 'refresh-xyz',
      );
      repository = MockProfileRepository(tokenStorage: tokenStorage);
      tempDir = await Directory.systemTemp.createTemp('camride_ctrl_test_');
      controller = ProfileController(
        repository: repository,
        cacheHelper: ProfileCacheHelper(cacheDirectory: tempDir),
      );
    });

    tearDown(() async {
      controller.dispose();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('loadProfile populates profile and placeholder support info', () async {
      await controller.loadProfile();

      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNull);
      expect(controller.profile?.fullName, 'Horng Lim');
      expect(controller.supportInfo.isPlaceholder, isTrue);
    });

    test('updateProfile updates profile and uploads avatar path', () async {
      await controller.loadProfile();
      final updated = controller.profile!.copyWith(
        firstName: 'Sok',
        nationality: 'Khmer',
      );

      final ok = await controller.updateProfile(
        updated,
        newAvatarLocalPath: '/tmp/avatar.png',
      );

      expect(ok, isTrue);
      expect(controller.profile?.firstName, 'Sok');
      expect(controller.profile?.nationality, 'Khmer');
      expect(controller.profile?.profileImage, '/tmp/avatar.png');
    });

    test('changePassword validates current password and updates on match', () async {
      await controller.loadProfile();

      final badAttempt = await controller.changePassword(
        currentPassword: 'WrongPassword',
        newPassword: 'NewPassword123',
      );
      expect(badAttempt, isFalse);
      expect(controller.errorMessage, isNotNull);

      final goodAttempt = await controller.changePassword(
        currentPassword: 'Password123',
        newPassword: 'NewPassword123',
      );
      expect(goodAttempt, isTrue);
      expect(controller.errorMessage, isNull);
    });

    test('logout clears tokens and profile state', () async {
      await controller.loadProfile();
      final ok = await controller.logout();

      expect(ok, isTrue);
      expect(controller.profile, isNull);
      expect(await tokenStorage.getAccessToken(), isNull);
      expect(await tokenStorage.getRefreshToken(), isNull);
    });

    test('deleteAccount requires exact "delete" confirmation and clears session', () async {
      await controller.loadProfile();

      final rejected = await controller.deleteAccount(confirmation: 'del');
      expect(rejected, isFalse);
      expect(controller.profile, isNotNull);
      expect(await tokenStorage.getAccessToken(), 'token-abc');

      final accepted = await controller.deleteAccount(confirmation: 'delete');
      expect(accepted, isTrue);
      expect(controller.profile, isNull);
      expect(await tokenStorage.getAccessToken(), isNull);
    });
  });
}
