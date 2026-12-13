import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:transport_app/feature/profile/data/models/passenger_profile.dart';
import 'package:transport_app/feature/profile/data/repositories/mock_profile_repository.dart';
import 'package:transport_app/feature/profile/data/services/profile_api_client.dart';
import 'package:transport_app/feature/profile/data/services/profile_cache_helper.dart';
import 'package:transport_app/feature/profile/data/services/profile_token_storage.dart';
import 'package:transport_app/feature/profile/localization/profile_localizations.dart';
import 'package:transport_app/feature/profile/screens/change_password_page.dart';
import 'package:transport_app/feature/profile/screens/contact_us_page.dart';
import 'package:transport_app/feature/profile/screens/edit_profile_page.dart';
import 'package:transport_app/feature/profile/screens/policy_page.dart';
import 'package:transport_app/feature/profile/screens/profile_page.dart';
import 'package:transport_app/feature/profile/state/profile_controller.dart';
import 'package:transport_app/feature/profile/widgets/delete_account_dialog.dart';
import 'package:transport_app/feature/profile/widgets/logout_confirm_dialog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late InMemoryProfileTokenStorage tokenStorage;
  late MockProfileRepository repository;
  late _FakeCacheHelper fakeCacheHelper;
  late ProfileController controller;
  late ProfileLocaleController localeController;

  setUp(() {
    tokenStorage = InMemoryProfileTokenStorage(
      initialAccessToken: 'access-1',
      initialRefreshToken: 'refresh-1',
    );
    repository = MockProfileRepository(tokenStorage: tokenStorage);
    fakeCacheHelper = _FakeCacheHelper(initialBytes: 4096);
    controller = ProfileController(
      repository: repository,
      cacheHelper: fakeCacheHelper,
    );
    localeController = ProfileLocaleController(initialLocale: const Locale('en'));
  });

  tearDown(() {
    controller.dispose();
    localeController.dispose();
  });

  Widget wrap(Widget child) => MaterialApp(home: child);

  testWidgets('ProfilePage displays profile and switches language via sheet',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        ProfilePage(
          controller: controller,
          localeController: localeController,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hello, Lim Horng'), findsOneWidget);
    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('English (EN)'), findsOneWidget);

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ភាសាខ្មែរ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('យល់ព្រម'));
    await tester.pumpAndSettle();

    expect(localeController.languageCode, 'km');
    expect(find.text('កែប្រែព័ត៌មាន'), findsOneWidget);
  });

  testWidgets('EditProfilePage updates name and nationality', (tester) async {
    await controller.loadProfile();

    await tester.pumpWidget(
      wrap(
        EditProfilePage(
          controller: controller,
          strings: const ProfileLocalizations(Locale('en')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Horng'), findsOneWidget);
    expect(find.text('Lim'), findsOneWidget);
    expect(find.text('Cambodian'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Horng'), 'Sok');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Cambodian'),
      'Khmer',
    );

    final saveBtn = find.text('Save Changes');
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(controller.profile?.firstName, 'Sok');
    expect(controller.profile?.nationality, 'Khmer');
  });

  testWidgets('EditProfilePage locks email and hides Change Password for social accounts',
      (tester) async {
    final socialRepo = MockProfileRepository(
      tokenStorage: tokenStorage,
      initialProfile: const PassengerProfile(
        passengerId: 2,
        firstName: 'Dara',
        lastName: 'Chan',
        email: 'dara@gmail.com',
        authProvider: 'google',
      ),
    );
    final socialCtrl = ProfileController(
      repository: socialRepo,
      cacheHelper: fakeCacheHelper,
    );
    addTearDown(socialCtrl.dispose);
    await socialCtrl.loadProfile();

    await tester.pumpWidget(
      wrap(
        EditProfilePage(
          controller: socialCtrl,
          strings: const ProfileLocalizations(Locale('en')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Change Password'), findsNothing);
    final emailField = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'dara@gmail.com'),
    );
    expect(emailField.enabled, isFalse);
  });

  testWidgets('ChangePasswordPage validates and updates password', (tester) async {
    await controller.loadProfile();

    await tester.pumpWidget(
      wrap(
        ChangePasswordPage(
          controller: controller,
          strings: const ProfileLocalizations(Locale('en')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Password123');
    await tester.enterText(fields.at(1), 'NewPass1234');
    await tester.enterText(fields.at(2), 'NewPass1234');

    await tester.tap(find.text('Update Password'));
    await tester.pumpAndSettle();

    expect(controller.errorMessage, isNull);
  });

  testWidgets('ClearCacheBottomSheet clears temp files and resets size to 0.0 MB',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        ProfilePage(
          controller: controller,
          localeController: localeController,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('4.0 KB'), findsOneWidget);

    await tester.tap(find.text('Clear Cache'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Clear Now'));
    await tester.pumpAndSettle();

    expect(find.text('0.0 MB'), findsOneWidget);
    expect(await tokenStorage.getAccessToken(), 'access-1');

    // Re-open when cacheBytes == 0: Clear Now should be disabled
    await tester.tap(find.text('Clear Cache'));
    await tester.pumpAndSettle();
    final clearBtn = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Clear Now'),
    );
    expect(clearBtn.onPressed, isNull);
  });

  testWidgets('ProfilePage shows retry UI when loadProfile fails',
      (tester) async {
    final failingRepo = _FailingProfileRepository(tokenStorage: tokenStorage);
    final failingCtrl = ProfileController(
      repository: failingRepo,
      cacheHelper: fakeCacheHelper,
    );
    addTearDown(failingCtrl.dispose);

    await tester.pumpWidget(
      wrap(
        ProfilePage(
          controller: failingCtrl,
          localeController: localeController,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('DeleteAccountDialog requires "delete" and triggers sign out',
      (tester) async {
    var signedOut = false;

    await tester.pumpWidget(
      wrap(
        ProfilePage(
          controller: controller,
          localeController: localeController,
          onSignedOut: () => signedOut = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete Account'));
    await tester.pumpAndSettle();

    final deleteBtn = find.descendant(
      of: find.byType(DeleteAccountDialog),
      matching: find.text('Delete'),
    );

    // Disabled initially
    await tester.tap(deleteBtn);
    await tester.pumpAndSettle();
    expect(signedOut, isFalse);

    await tester.enterText(
      find.descendant(
        of: find.byType(DeleteAccountDialog),
        matching: find.byType(TextFormField),
      ),
      'delete',
    );
    await tester.pumpAndSettle();

    await tester.tap(deleteBtn);
    await tester.pumpAndSettle();

    expect(signedOut, isTrue);
    expect(await tokenStorage.getAccessToken(), isNull);
  });

  testWidgets('LogoutConfirmDialog triggers logout and onSignedOut',
      (tester) async {
    var signedOut = false;

    await tester.pumpWidget(
      wrap(
        ProfilePage(
          controller: controller,
          localeController: localeController,
          onSignedOut: () => signedOut = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final logoutTile = find.text('Logout');
    await tester.ensureVisible(logoutTile);
    await tester.tap(logoutTile);
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(LogoutConfirmDialog),
        matching: find.text('Logout'),
      ),
    );
    await tester.pumpAndSettle();

    expect(signedOut, isTrue);
    expect(await tokenStorage.getAccessToken(), isNull);
  });

  testWidgets('ContactUsPage invokes injectable URI launcher and PolicyPage links to it',
      (tester) async {
    final launchedUris = <Uri>[];
    await controller.loadProfile();

    await tester.pumpWidget(
      wrap(
        PolicyPage(
          strings: const ProfileLocalizations(Locale('en')),
          supportInfo: controller.supportInfo,
          onLaunchUri: (uri) async {
            launchedUris.add(uri);
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Terms & Policy'), findsOneWidget);

    final helpLink = find.text('Help Center');
    await tester.ensureVisible(helpLink);
    await tester.tap(helpLink);
    await tester.pumpAndSettle();

    expect(find.byType(ContactUsPage), findsOneWidget);

    await tester.tap(find.text('Call Now'));
    await tester.pumpAndSettle();

    expect(launchedUris, hasLength(1));
    expect(launchedUris.first.scheme, 'tel');
  });
}

class _FakeCacheHelper extends ProfileCacheHelper {
  int _bytes;

  _FakeCacheHelper({int initialBytes = 0}) : _bytes = initialBytes;

  @override
  Future<int> getCacheSizeBytes() async => _bytes;

  @override
  Future<void> clearCache() async {
    _bytes = 0;
  }
}

class _FailingProfileRepository extends MockProfileRepository {
  _FailingProfileRepository({required super.tokenStorage});

  @override
  Future<PassengerProfile> fetchProfile() async {
    throw const ProfileApiException('Network error', statusCode: 500);
  }
}
