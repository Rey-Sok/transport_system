import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/app_alert.dart';
import '../../../core/widgets/app_loading.dart';
import '../models/data_structure.dart';
import '../providers/auth_provider.dart';
import 'login.dart';

class ResetPassword extends StatefulWidget {
  final String email;
  final String otp;
  final String? resetToken;

  const ResetPassword({
    super.key,
    required this.email,
    required this.otp,
    this.resetToken,
  });

  @override
  State<ResetPassword> createState() => _ResetPasswordState();
}

class _ResetPasswordState extends State<ResetPassword> {
  final AuthProvider _authProvider = AuthProvider();

  // Store new password.
  final TextEditingController passwordController = TextEditingController();

  // Store password confirmation.
  final TextEditingController confirmPasswordController = TextEditingController();

  // Track loading state.
  bool _isLoading = false;

  // Track password visibility.
  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  // Validate password strength.
  bool isValidPassword(String password) {
    return password.length >= 8;
  }

  // Reset password logic.
  Future<void> resetPassword() async {
    if (_isLoading) return;

    // Hide the keyboard.
    FocusScope.of(context).unfocus();

    // Get values and trim.
    String password = passwordController.text.trim();
    String confirmPassword = confirmPasswordController.text.trim();

    // Validate inputs.
    if (password.isEmpty || confirmPassword.isEmpty) {
      AppAlert.warning(
        'សូមបញ្ចូលពាក្យសម្ងាត់ទាំងអស់។',
        title: 'ព្រមាន!',
      );
      return;
    }

    if (!isValidPassword(password)) {
      AppAlert.warning(
        'ពាក្យសម្ងាត់ត្រូវមានយ៉ាងតិច ៨ តួអក្សរ។',
        title: 'ព្រមាន!',
      );
      return;
    }

    if (password != confirmPassword) {
      AppAlert.warning(
        'ពាក្យសម្ងាត់និងការបញ្ជាក់មិនដូចគ្នា។',
        title: 'ព្រមាន!',
      );
      return;
    }

    if (widget.resetToken == null || widget.resetToken!.isEmpty) {
      AppAlert.error(
        'រកមិនឃើញ Reset Token ទេ។ សូមព្យាយាមផ្ទៀងផ្ទាត់ម្តងទៀត។',
        title: 'បរាជ័យ!',
      );
      return;
    }

    setState(() => _isLoading = true);
    AppLoading.show();

    try {
      // Call reset password API.
      final resetRequest = ResetPasswordRequest(
        resetToken: widget.resetToken!,
        newPassword: password,
      );
      final result = await _authProvider.resetPassword(resetRequest.toJson());

      if (result != null) {
        // Show success message.
        AppAlert.success(
          'ពាក្យសម្ងាត់បានផ្លាស់ប្តូរដោះស្រាយលម្អិត។',
          title: 'ជោគជ័យ!',
        );

        // Navigate back to login screen.
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );
        }
      } else {
        // Show error message if something goes wrong.
        AppAlert.error(
          _authProvider.errorMessage ?? 'មានបញ្ហាក្នុងការផ្លាស់ប្តូរពាក្យសម្ងាត់។',
          title: 'បរាជ័យ!',
        );
      }
    } catch (error) {
      // Show error message if something goes wrong.
      AppAlert.error(
        'មានបញ្ហាក្នុងការផ្លាស់ប្តូរពាក្យសម្ងាត់។',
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
    passwordController.dispose();
    confirmPasswordController.dispose();
    _authProvider.dispose();
    super.dispose();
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
                        Navigator.pop(context);
                      },
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),

                    const SizedBox(height: AppSizes.md),

                    // Page title.
                    const Center(
                      child: Text(
                        'កំណត់ពាក្យសម្ងាត់ថ្មី',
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
                        'សូមបញ្ចូលពាក្យសម្ងាត់ថ្មីឲ្យបានមាំរឹង\nដើម្បីការពារគណនីរបស់អ្នក។',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSizes.xl),

                    // New password label.
                    const Text(
                      'ពាក្យសម្ងាត់ថ្មី',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: AppSizes.sm),

                    // New password input field.
                    TextField(
                      controller: passwordController,
                      obscureText: !isPasswordVisible,
                      keyboardType: TextInputType.visiblePassword,
                      textInputAction: TextInputAction.next,

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                      ),

                      cursorColor: AppColors.primaryColor,

                      decoration: InputDecoration(
                        hintText: 'បញ្ចូលពាក្យសម្ងាត់ថ្មី',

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

                        suffixIcon: GestureDetector(
                          onTap: () {
                            setState(() {
                              isPasswordVisible = !isPasswordVisible;
                            });
                          },
                          child: Icon(
                            isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: AppColors.textSecondary,
                          ),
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

                    const SizedBox(height: AppSizes.md),

                    // Confirm password label.
                    const Text(
                      'បញ្ជាក់ពាក្យសម្ងាត់',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: AppSizes.sm),

                    // Confirm password input field.
                    TextField(
                      controller: confirmPasswordController,
                      obscureText: !isConfirmPasswordVisible,
                      keyboardType: TextInputType.visiblePassword,
                      textInputAction: TextInputAction.done,

                      onSubmitted: (value) {
                        resetPassword();
                      },

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                      ),

                      cursorColor: AppColors.primaryColor,

                      decoration: InputDecoration(
                        hintText: 'បញ្ជាក់ពាក្យសម្ងាត់',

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

                        suffixIcon: GestureDetector(
                          onTap: () {
                            setState(() {
                              isConfirmPasswordVisible = !isConfirmPasswordVisible;
                            });
                          },
                          child: Icon(
                            isConfirmPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: AppColors.textSecondary,
                          ),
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

                    // Password hint.
                    const Row(
                      children: [
                        Icon(
                          Icons.shield,
                          color: AppColors.primaryColor,
                          size: 14,
                        ),

                        SizedBox(width: 6),

                        Expanded(
                          child: Text(
                            'ពាក្យសម្ងាត់ត្រូវមានយ៉ាងតិច ៨ តួអក្សរ',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSizes.lg),

                    // Reset password button.
                    SizedBox(
                      width: double.infinity,
                      height: 54,

                      child: ElevatedButton(
                        onPressed: _isLoading ? null : resetPassword,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          foregroundColor: AppColors.textOnPrimary,
                          elevation: 0,

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),

                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [

                            Text(
                              'កំណត់ពាក្យសម្ងាត់ថ្មី',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            SizedBox(width: AppSizes.sm),

                            Icon(
                              Icons.arrow_forward,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom footer.
            Padding(
              padding: const EdgeInsets.only(
                bottom: AppSizes.peddingY,
              ),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  const Text(
                    'មានគណនីរួចហើយ? ',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginPage()),
                        (route) => false,
                      );
                    },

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
