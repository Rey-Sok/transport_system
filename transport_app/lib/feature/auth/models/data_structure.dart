// 1. Login Request
class LoginRequest {
  final String email;
  final String password;
  final String userType;

  LoginRequest({
    required this.email,
    required this.password,
    this.userType = 'passenger',
  });

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    'user_type': userType,
  };
}

// 2. Register Passenger Request
class RegisterRequest {
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final String phone;
  final String? dateOfBirth;
  final String? gender;
  final String? nationality;

  RegisterRequest({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.dateOfBirth,
    this.gender,
    this.nationality,
  });

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    'first_name': firstName,
    'last_name': lastName,
    'phone_number': phone,
    if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
    if (gender != null) 'gender': gender,
    if (nationality != null) 'nationality': nationality,
  };
}

// 3. Refresh Token Request
class RefreshTokenRequest {
  final String refreshToken;

  RefreshTokenRequest({
    required this.refreshToken,
  });

  Map<String, dynamic> toJson() => {
    'refresh_token': refreshToken,
  };
}

// 4. Update Profile Request
class UpdateProfileRequest {
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? gender;
  final String? nationality;
  final String? dateOfBirth;
  final String? profileImage;

  UpdateProfileRequest({
    this.firstName,
    this.lastName,
    this.phone,
    this.gender,
    this.nationality,
    this.dateOfBirth,
    this.profileImage,
  });

  Map<String, dynamic> toJson() => {
    if (firstName != null) 'first_name': firstName,
    if (lastName != null) 'last_name': lastName,
    if (phone != null) 'phone_number': phone,
    if (gender != null) 'gender': gender,
    if (nationality != null) 'nationality': nationality,
    if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
    if (profileImage != null) 'profile_image': profileImage,
  };
}

// 5. Change Password Request
class ChangePasswordRequest {
  final String oldPassword;
  final String newPassword;
  final String confirmPassword;

  ChangePasswordRequest({
    required this.oldPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() => {
    'old_password': oldPassword,
    'new_password': newPassword,
    'confirm_password': confirmPassword,
  };
}

// 6. Forgot Password Request
class ForgotPasswordRequest {
  final String email;
  final String userType;

  ForgotPasswordRequest({
    required this.email,
    this.userType = 'passenger',
  });

  Map<String, dynamic> toJson() => {
    'email': email,
    'user_type': userType,
  };
}

// 7. Verify Reset Password OTP Request
class VerifyResetOtpRequest {
  final String email;
  final String otp;
  final String userType;

  VerifyResetOtpRequest({
    required this.email,
    required this.otp,
    this.userType = 'passenger',
  });

  Map<String, dynamic> toJson() => {
    'email': email,
    'otp': otp,
    'user_type': userType,
  };
}

// 8. Reset Password Request
class ResetPasswordRequest {
  final String resetToken;
  final String newPassword;

  ResetPasswordRequest({
    required this.resetToken,
    required this.newPassword,
  });

  Map<String, dynamic> toJson() => {
    'reset_token': resetToken,
    'new_password': newPassword,
  };
}