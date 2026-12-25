import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/pedding.dart';
import '../data/models/passenger_profile.dart';
import '../localization/profile_localizations.dart';
import '../state/profile_controller.dart';
import '../widgets/profile_button.dart';
import '../widgets/profile_card.dart';
import '../widgets/profile_date_picker.dart';
import '../widgets/profile_text_field.dart';
import 'change_password_page.dart';

enum AvatarSource { camera, gallery }

typedef AvatarPickerCallback = Future<String?> Function(AvatarSource source);

/// Edit Profile screen matching `Profile edit.png` + Nationality field.
class EditProfilePage extends StatefulWidget {
  final ProfileController controller;
  final ProfileLocalizations strings;
  final AvatarPickerCallback? onPickAvatar;

  const EditProfilePage({
    super.key,
    required this.controller,
    required this.strings,
    this.onPickAvatar,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _lastNameController;
  late final TextEditingController _firstNameController;
  late final TextEditingController _dobController;
  late final TextEditingController _nationalityController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordPreviewController;

  late PassengerProfile _initialProfile;
  late String _selectedGender;
  DateTime? _selectedDob;
  String? _newAvatarLocalPath;

  static const List<String> _genderCodes = ['MALE', 'FEMALE', 'OTHER'];

  @override
  void initState() {
    super.initState();
    _initialProfile =
        widget.controller.profile ??
        const PassengerProfile(
          passengerId: 0,
          firstName: '',
          lastName: '',
          email: '',
        );

    _lastNameController = TextEditingController(text: _initialProfile.lastName);
    _firstNameController = TextEditingController(
      text: _initialProfile.firstName,
    );
    _selectedGender = _genderCodes.contains(_initialProfile.gender)
        ? _initialProfile.gender!
        : 'MALE';
    _selectedDob = _initialProfile.dateOfBirth;
    _dobController = TextEditingController(
      text: _selectedDob != null ? _formatDate(_selectedDob!) : '',
    );
    _nationalityController = TextEditingController(
      text: _initialProfile.nationality ?? '',
    );
    _phoneController = TextEditingController(
      text: _stripDialCode(_initialProfile.phoneNumber ?? ''),
    );
    _emailController = TextEditingController(text: _initialProfile.email);
    _passwordPreviewController = TextEditingController(text: '••••••••••');
  }

  @override
  void dispose() {
    _lastNameController.dispose();
    _firstNameController.dispose();
    _dobController.dispose();
    _nationalityController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordPreviewController.dispose();
    super.dispose();
  }

  bool get _isDirty {
    return _lastNameController.text.trim() != _initialProfile.lastName ||
        _firstNameController.text.trim() != _initialProfile.firstName ||
        _selectedGender != (_initialProfile.gender ?? 'MALE') ||
        _selectedDob != _initialProfile.dateOfBirth ||
        _nationalityController.text.trim() !=
            (_initialProfile.nationality ?? '') ||
        _formatFullPhone() != (_initialProfile.phoneNumber ?? '') ||
        _emailController.text.trim() != _initialProfile.email ||
        _newAvatarLocalPath != null;
  }

  String _stripDialCode(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('+855')) {
      return trimmed.substring(4).trim();
    }
    return trimmed;
  }

  String _formatFullPhone() {
    final local = _phoneController.text.trim();
    if (local.isEmpty) return '';
    return '+855 $local';
  }

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d / $m / ${date.year}';
  }

  Future<void> _pickDob() async {
    final picked = await showProfileDatePicker(
      context: context,
      initialDate: _selectedDob ?? DateTime(1995, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDob = picked;
        _dobController.text = _formatDate(picked);
      });
    }
  }

  Future<void> _pickAvatar() async {
    final strings = widget.strings;
    final source = await showModalBottomSheet<AvatarSource>(
      context: context,
      backgroundColor: AppColors.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusLarge),
        ),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                strings.tr('choose_photo_source'),
                style: AppTextStyles.subtitle.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSizes.sm),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.primaryColor,
                ),
                title: Text(strings.tr('camera'), style: AppTextStyles.body),
                onTap: () => Navigator.of(ctx).pop(AvatarSource.camera),
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.primaryColor,
                ),
                title: Text(strings.tr('gallery'), style: AppTextStyles.body),
                onTap: () => Navigator.of(ctx).pop(AvatarSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;
    String? path;
    if (widget.onPickAvatar != null) {
      path = await widget.onPickAvatar!(source);
    } else {
      try {
        final picker = ImagePicker();
        final picked = await picker.pickImage(
          source: source == AvatarSource.camera
              ? ImageSource.camera
              : ImageSource.gallery,
          imageQuality: 85,
          maxWidth: 1024,
        );
        path = picked?.path;
      } on PlatformException {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(strings.tr('photo_picker_unavailable'))),
          );
        }
        return;
      }
    }
    if (path != null && path.isNotEmpty && mounted) {
      setState(() => _newAvatarLocalPath = path);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final updated = _initialProfile.copyWith(
      lastName: _lastNameController.text.trim(),
      firstName: _firstNameController.text.trim(),
      gender: _selectedGender,
      dateOfBirth: _selectedDob,
      nationality: _nationalityController.text.trim().isEmpty
          ? null
          : _nationalityController.text.trim(),
      phoneNumber: _formatFullPhone().isEmpty ? null : _formatFullPhone(),
      email: _initialProfile.isLocalAccount
          ? _emailController.text.trim()
          : _initialProfile.email,
    );

    final ok = await widget.controller.updateProfile(
      updated,
      newAvatarLocalPath: _newAvatarLocalPath,
    );

    if (!mounted) return;

    if (ok) {
      ProfileController.notifyProfileUpdated();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.strings.tr('profile_updated'))),
      );
      Navigator.of(context).pop(true);
    } else {
      final error =
          widget.controller.errorMessage ?? widget.strings.tr('generic_error');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _confirmDiscard() async {
    if (!_isDirty) {
      Navigator.of(context).pop(false);
      return;
    }

    final strings = widget.strings;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceColor,
        title: Text(strings.tr('discard_changes_title')),
        content: Text(strings.tr('discard_changes_message')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.tr('keep_editing')),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              strings.tr('discard'),
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.errorColor,
              ),
            ),
          ),
        ],
      ),
    );

    if (discard == true && mounted) {
      Navigator.of(context).pop(false);
    }
  }

  ImageProvider? _resolveAvatar() {
    final path = _newAvatarLocalPath ?? _initialProfile.profileImage;
    if (path != null && path.isNotEmpty) {
      if (path.startsWith('http://') || path.startsWith('https://')) {
        return NetworkImage(path);
      }
      final file = File(path);
      if (file.existsSync()) {
        return FileImage(file);
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final avatarImage = _resolveAvatar();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _confirmDiscard();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.peddingY,
                  vertical: AppSizes.sm,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _confirmDiscard,
                      icon: const Icon(
                        Icons.chevron_left_rounded,
                        color: AppColors.textOnPrimary,
                        size: 30,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        strings.tr('edit_profile'),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.subtitle.copyWith(
                          color: AppColors.textOnPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(strings.tr('edit_profile_info_hint')),
                          ),
                        );
                      },
                      icon: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.textOnPrimary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.textOnPrimary,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.peddingY,
                    AppSizes.sm,
                    AppSizes.peddingY,
                    AppSizes.lg,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: _pickAvatar,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.primaryColor,
                                    width: 3,
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 46,
                                  backgroundColor: AppColors.iconBackground,
                                  backgroundImage: avatarImage,
                                  child: avatarImage == null
                                      ? const Icon(
                                          Icons.person_rounded,
                                          color: AppColors.textSecondary,
                                          size: 48,
                                        )
                                      : null,
                                ),
                              ),
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.backgroundColor,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    color: AppColors.textOnPrimary,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSizes.sm),
                        Text(
                          strings.tr('tap_to_change_photo'),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textOnPrimary.withValues(
                              alpha: 0.7,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSizes.lg),
                        ProfileCard(
                          padding: const EdgeInsets.all(AppSizes.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: ProfileTextField(
                                      controller: _lastNameController,
                                      label: strings.tr('last_name'),
                                      validator: (v) =>
                                          (v == null || v.trim().isEmpty)
                                          ? strings.tr('field_required')
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(width: AppSizes.md),
                                  Expanded(
                                    child: ProfileTextField(
                                      controller: _firstNameController,
                                      label: strings.tr('first_name'),
                                      validator: (v) =>
                                          (v == null || v.trim().isEmpty)
                                          ? strings.tr('field_required')
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSizes.md),
                              Text(
                                strings.tr('gender'),
                                style: AppTextStyles.bodyMedium,
                              ),
                              const SizedBox(height: AppSizes.sm),
                              Row(
                                children: [
                                  _GenderChip(
                                    label: strings.tr('gender_male'),
                                    selected: _selectedGender == 'MALE',
                                    onTap: () => setState(
                                      () => _selectedGender = 'MALE',
                                    ),
                                  ),
                                  const SizedBox(width: AppSizes.sm),
                                  _GenderChip(
                                    label: strings.tr('gender_female'),
                                    selected: _selectedGender == 'FEMALE',
                                    onTap: () => setState(
                                      () => _selectedGender = 'FEMALE',
                                    ),
                                  ),
                                  const SizedBox(width: AppSizes.sm),
                                  _GenderChip(
                                    label: strings.tr('gender_other'),
                                    selected: _selectedGender == 'OTHER',
                                    onTap: () => setState(
                                      () => _selectedGender = 'OTHER',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSizes.md),
                              ProfileTextField(
                                controller: _dobController,
                                label: strings.tr('date_of_birth'),
                                hintText: strings.tr('select_birth_date'),
                                prefixIcon: Icons.calendar_today_outlined,
                                readOnly: true,
                                onTap: _pickDob,
                              ),
                              const SizedBox(height: AppSizes.md),
                              ProfileTextField(
                                controller: _nationalityController,
                                label: strings.tr('nationality'),
                                hintText: strings.tr('nationality_hint'),
                                prefixIcon: Icons.public_rounded,
                              ),
                              const SizedBox(height: AppSizes.md),
                              Text(
                                strings.tr('phone_number'),
                                style: AppTextStyles.bodyMedium,
                              ),
                              const SizedBox(height: AppSizes.sm),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 50,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppPadding.md,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.iconBackground,
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.radiusMedium,
                                      ),
                                      border: Border.all(
                                        color: AppColors.borderColor,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          '🇰🇭',
                                          style: AppTextStyles.subtitle,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '+855',
                                          style: AppTextStyles.bodyMedium,
                                        ),
                                        const SizedBox(width: 2),
                                        const Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 18,
                                          color: AppColors.textSecondary,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSizes.sm),
                                  Expanded(
                                    child: ProfileTextField(
                                      controller: _phoneController,
                                      keyboardType: TextInputType.phone,
                                      validator: (v) {
                                        final digits = (v ?? '').replaceAll(
                                          RegExp(r'\s+'),
                                          '',
                                        );
                                        if (digits.isNotEmpty &&
                                            digits.length < 8) {
                                          return strings.tr('invalid_phone');
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSizes.md),
                              ProfileTextField(
                                controller: _emailController,
                                label: strings.tr('email'),
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                enabled: false,
                                hintText: _initialProfile.isLocalAccount
                                    ? null
                                    : strings.tr('email_social_locked'),
                              ),
                              if (_initialProfile.isLocalAccount) ...[
                                const SizedBox(height: AppSizes.md),
                                ProfileTextField(
                                  controller: _passwordPreviewController,
                                  label: strings.tr('password'),
                                  prefixIcon: Icons.lock_outline_rounded,
                                  readOnly: true,
                                  obscureText: true,
                                  labelTrailing: GestureDetector(
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => ChangePasswordPage(
                                            controller: widget.controller,
                                            strings: strings,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      strings.tr('change_password'),
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: AppColors.primaryColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSizes.lg),
                        ListenableBuilder(
                          listenable: widget.controller,
                          builder: (context, _) {
                            return ProfileButton(
                              label: strings.tr('save_changes'),
                              trailingIcon: Icons.check_rounded,
                              borderRadius: AppSizes.md,
                              hasShadow: true,
                              isLoading: widget.controller.isSaving,
                              onPressed: _save,
                            );
                          },
                        ),
                        const SizedBox(height: AppSizes.sm),
                        TextButton(
                          onPressed: _confirmDiscard,
                          child: Text(
                            strings.tr('cancel'),
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textOnPrimary.withValues(
                                alpha: 0.75,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenderChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _GenderChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.surfaceColor : AppColors.iconBackground,
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
            border: Border.all(
              color: selected ? AppColors.primaryColor : AppColors.borderColor,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(
              color: selected ? AppColors.primaryColor : AppColors.textColor,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
