import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/pedding.dart';
import '../localization/profile_localizations.dart';
import '../state/profile_controller.dart';
import '../widgets/profile_button.dart';
import '../widgets/profile_card.dart';
import '../widgets/profile_text_field.dart';

/// Standard authenticated Change Password screen (Current / New / Confirm).
class ChangePasswordPage extends StatefulWidget {
  final ProfileController controller;
  final ProfileLocalizations strings;

  const ChangePasswordPage({
    super.key,
    required this.controller,
    required this.strings,
  });

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final ok = await widget.controller.changePassword(
      currentPassword: _currentController.text,
      newPassword: _newController.text,
    );

    if (!mounted) return;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.strings.tr('password_updated'))),
      );
      Navigator.of(context).pop(true);
    } else {
      final error =
          widget.controller.errorMessage ?? widget.strings.tr('generic_error');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.peddingY,
                vertical: AppSizes.md,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: AppColors.textOnPrimary,
                      size: 30,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      strings.tr('change_password_title'),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.subtitle.copyWith(
                        color: AppColors.textOnPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.peddingY),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.tr('change_password_subtitle'),
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textOnPrimary.withValues(alpha: 0.75),
                        ),
                      ),
                      const SizedBox(height: AppSizes.md),
                      ProfileCard(
                        padding: const EdgeInsets.all(AppSizes.md),
                        child: Column(
                          children: [
                            ListenableBuilder(
                              listenable: widget.controller,
                              builder: (context, _) {
                                final error = widget.controller.errorMessage;
                                if (error == null) {
                                  return const SizedBox.shrink();
                                }
                                return Container(
                                  width: double.infinity,
                                  margin: const EdgeInsets.only(
                                    bottom: AppSizes.md,
                                  ),
                                  padding: const EdgeInsets.all(AppPadding.md),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFDECEC),
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radiusMedium,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline_rounded,
                                        color: AppColors.errorColor,
                                        size: 18,
                                      ),
                                      const SizedBox(width: AppSizes.sm),
                                      Expanded(
                                        child: Text(
                                          error,
                                          style: AppTextStyles.caption.copyWith(
                                            color: AppColors.errorColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            ProfileTextField(
                              controller: _currentController,
                              label: strings.tr('current_password'),
                              prefixIcon: Icons.lock_outline_rounded,
                              obscureText: _hideCurrent,
                              onChanged: (_) => widget.controller.clearError(),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _hideCurrent
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppColors.textSecondary,
                                ),
                                onPressed: () => setState(
                                  () => _hideCurrent = !_hideCurrent,
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return strings.tr('field_required');
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSizes.md),
                            ProfileTextField(
                              controller: _newController,
                              label: strings.tr('new_password'),
                              prefixIcon: Icons.lock_reset_rounded,
                              obscureText: _hideNew,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _hideNew
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppColors.textSecondary,
                                ),
                                onPressed: () =>
                                    setState(() => _hideNew = !_hideNew),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return strings.tr('field_required');
                                }
                                if (v.length < 8) {
                                  return strings.tr('password_min_length');
                                }
                                if (v == _currentController.text) {
                                  return strings.tr('password_same_as_current');
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSizes.md),
                            ProfileTextField(
                              controller: _confirmController,
                              label: strings.tr('confirm_new_password'),
                              prefixIcon: Icons.verified_user_outlined,
                              obscureText: _hideConfirm,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _hideConfirm
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppColors.textSecondary,
                                ),
                                onPressed: () => setState(
                                  () => _hideConfirm = !_hideConfirm,
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return strings.tr('field_required');
                                }
                                if (v != _newController.text) {
                                  return strings.tr('password_mismatch');
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSizes.lg),
                      ListenableBuilder(
                        listenable: widget.controller,
                        builder: (context, _) {
                          return ProfileButton(
                            label: strings.tr('update_password'),
                            trailingIcon: Icons.check_rounded,
                            isLoading: widget.controller.isSaving,
                            onPressed: _submit,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
