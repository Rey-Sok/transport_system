import 'package:flutter_test/flutter_test.dart';
import 'package:cam_ride/feature/auth/models/data_structure.dart';

void main() {
  test(
    'register request serializes API fields without confirmation password',
    () {
      final request = RegisterRequest(
        email: 'person@example.com',
        password: 'secure-password',
        firstName: 'First',
        lastName: 'Last',
        phone: '0123456789',
        dateOfBirth: '2000-01-02',
        gender: 'MALE',
      );

      expect(request.toJson(), {
        'email': 'person@example.com',
        'password': 'secure-password',
        'first_name': 'First',
        'last_name': 'Last',
        'phone_number': '0123456789',
        'date_of_birth': '2000-01-02',
        'gender': 'MALE',
      });
    },
  );
}
