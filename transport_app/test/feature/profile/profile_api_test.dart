import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:transport_app/feature/profile/data/models/passenger_profile.dart';
import 'package:transport_app/feature/profile/data/repositories/api_profile_repository.dart';
import 'package:transport_app/feature/profile/data/services/profile_api_client.dart';
import 'package:transport_app/feature/profile/data/services/profile_token_storage.dart';

class _RecordedRequest {
  final String method;
  final String path;
  final Map<String, String> headers;
  final Map<String, dynamic>? body;

  _RecordedRequest({
    required this.method,
    required this.path,
    required this.headers,
    required this.body,
  });
}

void main() {
  late HttpServer server;
  late List<_RecordedRequest> requests;
  late Future<void> Function(HttpRequest req, _RecordedRequest recorded) handler;
  late InMemoryProfileTokenStorage tokenStorage;
  late ProfileApiClient apiClient;
  late ApiProfileRepository repository;

  setUp(() async {
    requests = [];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      final rawBody = await utf8.decoder.bind(req).join();
      final decodedBody = rawBody.isEmpty
          ? null
          : jsonDecode(rawBody) as Map<String, dynamic>;
      final headers = <String, String>{};
      req.headers.forEach((name, values) {
        headers[name.toLowerCase()] = values.join(',');
      });

      final recorded = _RecordedRequest(
        method: req.method,
        path: req.uri.path,
        headers: headers,
        body: decodedBody,
      );
      requests.add(recorded);
      await handler(req, recorded);
    });

    tokenStorage = InMemoryProfileTokenStorage(
      initialAccessToken: 'access-initial',
      initialRefreshToken: 'refresh-initial',
    );
    apiClient = ProfileApiClient(
      baseUrl: 'http://${server.address.address}:${server.port}',
      tokenStorage: tokenStorage,
    );
    repository = ApiProfileRepository(
      apiClient: apiClient,
      tokenStorage: tokenStorage,
    );
  });

  tearDown(() async {
    await server.close(force: true);
  });

  Future<void> writeJson(
    HttpRequest req,
    int statusCode,
    Map<String, dynamic> body,
  ) async {
    req.response.statusCode = statusCode;
    req.response.headers.contentType = ContentType.json;
    req.response.write(jsonEncode(body));
    await req.response.close();
  }

  test('GET /api/v1/me sends Bearer token and parses confirmed response structure',
      () async {
    handler = (req, recorded) async {
      await writeJson(req, 200, {
        'data': {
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
        },
        'message': 'Profile retrieved',
        'success': true,
      });
    };

    final profile = await repository.fetchProfile();
    expect(requests, hasLength(1));
    expect(requests.first.method, 'GET');
    expect(requests.first.path, '/api/v1/me');
    expect(requests.first.headers['authorization'], 'Bearer access-initial');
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
  });

  test('PUT /api/v1/me sends snake_case payload without date_of_birth or email',
      () async {
    handler = (req, recorded) async {
      await writeJson(req, 200, {
        'success': true,
        'data': {
          'passenger_id': 10,
          'first_name': 'Sok',
          'last_name': 'Lim',
          'gender': 'FEMALE',
          'nationality': 'Khmer',
          'email': 'horng@example.com',
          'phone_number': '+855 99999999',
          'auth_provider': 'local',
        },
      });
    };

    final updated = await repository.updateProfile(
      PassengerProfile(
        passengerId: 10,
        firstName: 'Sok',
        lastName: 'Lim',
        gender: 'FEMALE',
        nationality: 'Khmer',
        dateOfBirth: DateTime(1995, 5, 1),
        email: 'changed@example.com',
        phoneNumber: '+855 99999999',
      ),
    );

    expect(requests.first.method, 'PUT');
    expect(requests.first.path, '/api/v1/me');
    expect(requests.first.body, {
      'first_name': 'Sok',
      'last_name': 'Lim',
      'gender': 'FEMALE',
      'nationality': 'Khmer',
      'phone_number': '+855 99999999',
    });
    expect(updated.firstName, 'Sok');
    expect(updated.gender, 'FEMALE');
  });

  test('PATCH /api/v1/change-password sends snake_case password fields',
      () async {
    handler = (req, recorded) async {
      await writeJson(req, 200, {'success': true, 'message': 'Updated'});
    };

    await repository.changePassword(
      currentPassword: 'old-password',
      newPassword: 'new-password-123',
    );

    expect(requests.first.method, 'PATCH');
    expect(requests.first.path, '/api/v1/change-password');
    expect(requests.first.body, {
      'current_password': 'old-password',
      'new_password': 'new-password-123',
    });
  });

  test('parses nested SwaggerErrorResponse error.message cleanly', () async {
    handler = (req, recorded) async {
      await writeJson(req, 400, {
        'success': false,
        'error': {
          'code': 'INVALID_PASSWORD',
          'message': 'Current password is incorrect',
        },
      });
    };

    await expectLater(
      repository.changePassword(
        currentPassword: 'wrong',
        newPassword: 'new-password-123',
      ),
      throwsA(
        isA<ProfileApiException>()
            .having((e) => e.statusCode, 'statusCode', 400)
            .having((e) => e.message, 'message', 'Current password is incorrect'),
      ),
    );
  });

  test('refreshes token once on 401 and retries original request', () async {
    handler = (req, recorded) async {
      if (recorded.path == '/api/v1/refresh') {
        expect(recorded.body, {'refresh_token': 'refresh-initial'});
        await writeJson(req, 200, {
          'success': true,
          'data': {
            'access_token': 'access-refreshed',
            'refresh_token': 'refresh-rotated',
            'expires_in': 900,
            'token_type': 'Bearer',
          },
        });
        return;
      }

      if (recorded.headers['authorization'] == 'Bearer access-initial') {
        await writeJson(req, 401, {
          'success': false,
          'message': 'Token expired',
        });
        return;
      }

      await writeJson(req, 200, {
        'success': true,
        'data': {
          'passenger_id': 10,
          'first_name': 'Horng',
          'last_name': 'Lim',
          'email': 'horng@example.com',
        },
      });
    };

    final profile = await repository.fetchProfile();

    expect(profile.passengerId, 10);
    expect(
      requests.map((r) => '${r.method} ${r.path}').toList(),
      [
        'GET /api/v1/me',
        'POST /api/v1/refresh',
        'GET /api/v1/me',
      ],
    );
    expect(await tokenStorage.getAccessToken(), 'access-refreshed');
    expect(await tokenStorage.getRefreshToken(), 'refresh-rotated');
  });

  test('deduplicates concurrent 401 refreshes into a single refresh call',
      () async {
    handler = (req, recorded) async {
      if (recorded.path == '/api/v1/refresh') {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await writeJson(req, 200, {
          'success': true,
          'data': {
            'access_token': 'access-2',
            'refresh_token': 'refresh-2',
          },
        });
        return;
      }

      if (recorded.headers['authorization'] == 'Bearer access-initial') {
        await writeJson(req, 401, {'success': false, 'message': 'Expired'});
        return;
      }

      await writeJson(req, 200, {
        'success': true,
        'data': {
          'passenger_id': 10,
          'first_name': 'Horng',
          'last_name': 'Lim',
          'email': 'horng@example.com',
        },
      });
    };

    await Future.wait([
      repository.fetchProfile(),
      repository.fetchProfile(),
    ]);

    final refreshCalls =
        requests.where((r) => r.path == '/api/v1/refresh').length;
    expect(refreshCalls, 1);
  });

  test('clears tokens and throws without infinite loop when refresh fails',
      () async {
    handler = (req, recorded) async {
      await writeJson(req, 401, {
        'success': false,
        'message': 'Unauthorized',
      });
    };

    await expectLater(
      repository.fetchProfile(),
      throwsA(
        isA<ProfileApiException>()
            .having((e) => e.statusCode, 'statusCode', 401),
      ),
    );

    expect(
      requests.map((r) => '${r.method} ${r.path}').toList(),
      ['GET /api/v1/me', 'POST /api/v1/refresh'],
    );
    expect(await tokenStorage.getAccessToken(), isNull);
    expect(await tokenStorage.getRefreshToken(), isNull);
  });

  test('POST /api/v1/logout sends refresh_token and clears local tokens',
      () async {
    handler = (req, recorded) async {
      await writeJson(req, 200, {'success': true});
    };

    await repository.logout();

    expect(requests.first.method, 'POST');
    expect(requests.first.path, '/api/v1/logout');
    expect(requests.first.body, {'refresh_token': 'refresh-initial'});
    expect(await tokenStorage.getAccessToken(), isNull);
    expect(await tokenStorage.getRefreshToken(), isNull);
  });

  test('unsupported endpoints return 501 without calling undocumented routes',
      () async {
    handler = (req, recorded) async {
      fail('Should not call backend for undocumented endpoints');
    };

    await expectLater(
      repository.deleteAccount(confirmation: 'delete'),
      throwsA(
        isA<ProfileApiException>().having((e) => e.statusCode, 'statusCode', 501),
      ),
    );
    await expectLater(
      repository.uploadAvatar('/tmp/a.png'),
      throwsA(
        isA<ProfileApiException>().having((e) => e.statusCode, 'statusCode', 501),
      ),
    );

    final support = await repository.fetchSupportInfo();
    expect(support.isPlaceholder, isTrue);
    expect(requests, isEmpty);
  });
}
