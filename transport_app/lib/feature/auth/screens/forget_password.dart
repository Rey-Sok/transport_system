import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/app_alert.dart';
import '../../../core/widgets/app_loading.dart';
import '../models/data_structure.dart';
import '../providers/auth_provider.dart';
import 'otp_input.dart';
import 'reset_password.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  final AuthProvider _authProvider = AuthProvider();

  // Store the email entered by the user.
  final TextEditingController emailController = TextEditingController();

  // Store the OTP entered by the user.
  final TextEditingController otpController = TextEditingController();

  // Track loading state.
  bool _isLoading = false;

  // Track which step user is on (0 = email, 1 = OTP verification).
  int currentStep = 0;

  // Check whether the email format is correct.
  bool isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  // Check whether OTP format is correct (6 digits).
  bool isValidOtp(String otp) {
    return RegExp(r'^\d{6}$').hasMatch(otp);
  }

  // Send OTP to the user's email.
  Future<void> sendOtp() async {
    if (_isLoading) return;

    // Hide the keyboard.
    FocusScope.of(context).unfocus();

    // Get email and remove unnecessary spaces.
    String email = emailController.text.trim();

    // Check if email is empty or invalid.
    if (!isValidEmail(email)) {
      AppAlert.warning(
        'សូមបញ្ចូលអ៊ីមែលឲ្យបានត្រឹមត្រូវ។',
        title: 'ព្រមាន!',
      );
      return;
    }

    setState(() => _isLoading = true);
    AppLoading.show();

    try {
      // Call forgot password API.
      final forgotRequest = ForgotPasswordRequest(email: email);
      final result = await _authProvider.forgotPassword(forgotRequest.toJson());

      if (result != null) {
        // Show success message.
        AppAlert.success(
          'បានផ្ញើលេខកូដទៅកាន់អ៊ីមែលរបស់អ្នក។',
          title: 'ជោគជ័យ!',
        );

        // Move to OTP verification step.
        setState(() {
          currentStep = 1;
        });
      } else {
        // Show error message if something goes wrong.
        AppAlert.error(
          _authProvider.errorMessage ?? 'មានបញ្ហាក្នុងការផ្ញើលេខកូដ។',
          title: 'បរាជ័យ!',
        );
      }
    } catch (error) {
      AppAlert.error(
        'មានបញ្ហាក្នុងការផ្ញើលេខកូដ។',
        title: 'បរាជ័យ!',
      );
    } finally {
      AppLoading.hide();
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Verify OTP entered by the user.
  Future<void> verifyOtp() async {
    if (_isLoading) return;

    // Hide the keyboard.
    FocusScope.of(context).unfocus();

    // Get OTP and email and remove unnecessary spaces.
    String otp = otpController.text.trim();
    String email = emailController.text.trim();

    // Check if OTP is empty or invalid.
    if (!isValidOtp(otp)) {
      AppAlert.warning(
        'សូមបញ្ចូលលេខកូដ ៦ ខ្ទង់ឲ្យបានត្រឹមត្រូវ។',
        title: 'ព្រមាន!',
      );
      return;
    }

    setState(() => _isLoading = true);
    AppLoading.show();

    try {
      // Call verify OTP API.
      final verifyRequest = VerifyResetOtpRequest(
        email: email,
        otp: otp,
      );
      final result = await _authProvider.verifyResetOtp(verifyRequest.toJson());

      if (result != null) {
        // Extract reset_token if provided by backend response.
        String? resetToken;
        if (result is Map<String, dynamic> &&
            result['data'] is Map<String, dynamic>) {
          resetToken = result['data']['reset_token'];
        }

        // Show success message.
        AppAlert.success(
          'លេខកូដបានផ្ទៀងផ្ទាត់',
          title: 'ជោគជ័យ!',
        );

        // Navigate to reset password screen.
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ResetPassword(
                email: email,
                otp: otp,
                resetToken: resetToken,
              ),
            ),
          );
        }
      } else {
        AppAlert.error(
          _authProvider.errorMessage ?? 'លេខកូដមិនត្រឹមត្រូវ។',
          title: 'បរាជ័យ!',
        );
      }
    } catch (error) {
      AppAlert.error(
        'មានបញ្ហាក្នុងការផ្ទៀងផ្ទាត់លេខកូដ។',
        title: 'បរាជ័យ!',
      );
    } finally {
      AppLoading.hide();
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Release controller when this screen is destroyed.
  @override
  void dispose() {
    emailController.dispose();
    otpController.dispose();
    _authProvider.dispose();
    super.dispose();
  }

  // Shared style for the main orange button.
  Widget _primaryButton({
    required String label,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: AppColors.textOnPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: AppSizes.sm),
            const Icon(Icons.arrow_forward, size: 18),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Main content.
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.peddingX,
                  vertical: AppSizes.peddingY,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back button.
                    GestureDetector(
                      onTap: () {
                        if (currentStep == 1) {
                          setState(() => currentStep = 0);
                          otpController.clear();
                        } else {
                          Navigator.pop(context);
                        }
                      },
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),

                    const SizedBox(height: AppSizes.md),

                    if (currentStep == 0) ...[
                      // ===== STEP 1: Email Input =====

                      // Page title.
                      const Center(
                        child: Text(
                          'ភ្លេចពាក្យសម្ងាត់?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSizes.sm),

                      // Page description.
                      const Center(
                        child: Text(
                          'សូមបញ្ចូលអ៊ីមែលដែលបានចុះឈ្មោះ ដើម្បីទទួលលេខកូដ\nផ្ទៀងផ្ទាត់ (OTP) សម្រាប់កំណត់ពាក្យសម្ងាត់ថ្មី។',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            height: 1.6,
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSizes.xl),

                      // Email label.
                      const Text(
                        'អ៊ីមែល',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: AppSizes.sm),

                      // Email input field.
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (value) => sendOtp(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                        cursorColor: AppColors.primaryColor,
                        decoration: InputDecoration(
                          hintText: 'បញ្ចូលអ៊ីមែល',
                          hintStyle: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 15,
                          ),
                          filled: true,
                          fillColor: AppColors.cardLen.withOpacity(0.35),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.md,
                            vertical: AppSizes.peddingY,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: AppColors.cardLen,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: AppColors.primaryColor,
                              width: 1.2,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSizes.sm),

                      // Email hint.
                      const Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            color: AppColors.primaryColor,
                            size: 14,
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'យើងនឹងផ្ញើលេខកូដ ៦ ខ្ទង់ទៅកាន់អ៊ីមែលរបស់អ្នក',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSizes.lg),

                      // Send OTP button.
                      _primaryButton(
                        label: 'ផ្ញើកូដផ្ទៀងផ្ទាត់',
                        onPressed: _isLoading ? null : sendOtp,
                      ),
                    ] else ...[
                      // ===== STEP 2: OTP Verification =====

                      // Page title.
                      const Center(
                        child: Text(
                          'ផ្ទៀងផ្ទាត់លេខកូដ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSizes.sm),

                      // Page description.
                      Center(
                        child: Text(
                          'យើងបានផ្ញើលេខកូដ ៦ ខ្ទង់ទៅកាន់\n${emailController.text}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            height: 1.6,
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSizes.xl),

                      // OTP label.
                      const Text(
                        'លេខកូដផ្ទៀងផ្ទាត់',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: AppSizes.sm),

                      // OTP input (circle style).
                      OtpInput(
                        controller: otpController,
                        length: 6,
                        onCompleted: (_) => verifyOtp(),
                      ),

                      const SizedBox(height: AppSizes.sm),

                      // OTP hint.
                      const Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: AppColors.primaryColor,
                            size: 14,
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'សូមបញ្ចូលលេខកូដដែលបានផ្ញើទៅអ៊ីមែល',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSizes.lg),

                      // Verify OTP button.
                      _primaryButton(
                        label: 'ផ្ទៀងផ្ទាត់លេខកូដ',
                        onPressed: _isLoading ? null : verifyOtp,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Bottom footer.
            Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.peddingY),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'ចាំពាក្យសម្ងាត់វិញហើយ? ',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Text(
                      'ចូលគណនី',
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}