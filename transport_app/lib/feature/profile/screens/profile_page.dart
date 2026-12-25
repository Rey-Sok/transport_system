import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../auth/screens/login.dart';
import '../data/repositories/api_profile_repository.dart';
import '../data/services/profile_api_client.dart';
import '../data/services/profile_local_avatar_storage.dart';
import '../data/services/profile_token_storage.dart';
import '../localization/profile_localizations.dart';
import '../state/profile_controller.dart';
import '../widgets/clear_cache_bottom_sheet.dart';
import '../widgets/delete_account_dialog.dart';
import '../widgets/language_bottom_sheet.dart';
import '../widgets/logout_confirm_dialog.dart';
import '../widgets/profile_card.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_menu_tile.dart';
import 'contact_us_page.dart';
import 'edit_profile_page.dart';
import 'policy_page.dart';

/// Main Profile / Account hub screen matching `Profile Screan.png`.
class ProfilePage extends StatefulWidget {
  final ProfileController? controller;
  final ProfileLocaleController? localeController;
  final AvatarPickerCallback? onPickAvatar;
  final ExternalUriLauncher? onLaunchUri;
  final VoidCallback? onSignedOut;

  const ProfilePage({
    super.key,
    this.controller,
    this.localeController,
    this.onPickAvatar,
    this.onLaunchUri,
    this.onSignedOut,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileController _controller;
  late final bool _ownsController;
  late final ProfileLocaleController _localeController;
  late final bool _ownsLocaleController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    if (widget.controller != null) {
      _controller = widget.controller!;
    } else {
      final tokenStorage = SecureProfileTokenStorage();
      _controller = ProfileController(
        repository: ApiProfileRepository(
          apiClient: ProfileApiClient(tokenStorage: tokenStorage),
          tokenStorage: tokenStorage,
        ),
        localAvatarStorage: const LocalProfileAvatarStorage(),
      );
    }

    _ownsLocaleController = widget.localeController == null;
    _localeController = widget.localeController ?? ProfileLocaleController();
    if (_ownsLocaleController) {
      _localeController.loadSavedLocale();
    }

    _controller.loadProfile();
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    if (_ownsLocaleController) _localeController.dispose();
    super.dispose();
  }

  void _navigateToLogin() {
    if (widget.onSignedOut != null) {
      widget.onSignedOut!();
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Future<void> _openLanguageSheet(ProfileLocalizations strings) async {
    final selectedCode = await LanguageBottomSheet.show(
      context,
      currentLanguageCode: _localeController.languageCode,
    );
    if (selectedCode != null) {
      _localeController.setLocale(Locale(selectedCode));
    }
  }

  Future<void> _openClearCacheSheet(ProfileLocalizations strings) async {
    final confirmed = await ClearCacheBottomSheet.show(
      context,
      cacheBytes: _controller.cacheBytes,
      formattedCacheSize: _controller.formattedCacheSize,
      strings: strings,
    );
    if (confirmed == true) {
      await _controller.clearCache();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(strings.tr('cache_cleared'))));
    }
  }

  Future<void> _handleLogout(ProfileLocalizations strings) async {
    final confirmed = await LogoutConfirmDialog.show(context, strings: strings);
    if (confirmed != true) return;

    final ok = await _controller.logout();
    if (!mounted) return;
    if (ok) {
      _navigateToLogin();
    } else if (_controller.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_controller.errorMessage!)));
    }
  }

  Future<void> _handleDeleteAccount(ProfileLocalizations strings) async {
    final confirmation = await DeleteAccountDialog.show(
      context,
      strings: strings,
    );
    if (confirmation == null) return;

    final ok = await _controller.deleteAccount(confirmation: confirmation);
    if (!mounted) return;
    if (ok) {
      _navigateToLogin();
    } else if (_controller.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_controller.errorMessage!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProfileLocaleScope(
      controller: _localeController,
      child: ListenableBuilder(
        listenable: Listenable.merge([_controller, _localeController]),
        builder: (context, _) {
          final strings = _localeController.strings;
          final profile = _controller.profile;

          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            body: SafeArea(
              child: _controller.isLoading && profile == null
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryColor,
                      ),
                    )
                  : profile == null && _controller.errorMessage != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSizes.lg),
                        child: ProfileCard(
                          padding: const EdgeInsets.all(AppSizes.lg),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                color: AppColors.errorColor,
                                size: 40,
                              ),
                              const SizedBox(height: AppSizes.md),
                              Text(
                                strings.tr('load_profile_error'),
                                textAlign: TextAlign.center,
                                style: AppTextStyles.body,
                              ),
                              if (_controller.errorMessage != null) ...[
                                const SizedBox(height: AppSizes.sm),
                                Text(
                                  _controller.errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSizes.md),
                              TextButton(
                                onPressed: _controller.loadProfile,
                                child: Text(
                                  strings.tr('retry'),
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.primaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.peddingY,
                        AppSizes.peddingX,
                        AppSizes.peddingY,
                        AppSizes.xl,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ProfileHeader(
                            displayName: profile != null
                                ? '${profile.lastName} ${profile.firstName}'
                                      .trim()
                                : '',
                            profileImage: profile?.profileImage,
                          ),
                          const SizedBox(height: AppSizes.lg),
                          ProfileCard(
                            child: ProfileMenuTile(
                              icon: Icons.person_outline_rounded,
                              iconColor: AppColors.primaryColor,
                              iconBackgroundColor: AppColors.timerBackground,
                              title: strings.tr('edit_profile'),
                              subtitle: strings.tr('edit_profile_subtitle'),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => EditProfilePage(
                                      controller: _controller,
                                      strings: strings,
                                      onPickAvatar: widget.onPickAvatar,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: AppSizes.md),
                          Padding(
                            padding: const EdgeInsets.only(
                              left: AppSizes.xs,
                              bottom: AppSizes.sm,
                            ),
                            child: Text(
                              strings.tr('settings'),
                              style: AppTextStyles.label.copyWith(
                                color: AppColors.textOnPrimary.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                            ),
                          ),
                          ProfileCard(
                            child: Column(
                              children: [
                                ProfileMenuTile(
                                  icon: Icons.translate_rounded,
                                  iconColor: const Color(0xFF7C3AED),
                                  iconBackgroundColor: const Color(0xFFF3E8FF),
                                  title: strings.tr('language'),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: AppSizes.xs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.timerBackground,
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.radiusSmall,
                                      ),
                                    ),
                                    child: Text(
                                      strings.tr('language_badge'),
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.primaryColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  onTap: () => _openLanguageSheet(strings),
                                ),
                                const Divider(
                                  height: 1,
                                  color: AppColors.borderColor,
                                ),
                                ProfileMenuTile(
                                  icon: Icons.phone_outlined,
                                  iconColor: AppColors.successColor,
                                  iconBackgroundColor: const Color(0xFFE8F5E9),
                                  title: strings.tr('contact_us'),
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => ContactUsPage(
                                          supportInfo: _controller.supportInfo,
                                          strings: strings,
                                          onLaunchUri: widget.onLaunchUri,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const Divider(
                                  height: 1,
                                  color: AppColors.borderColor,
                                ),
                                ProfileMenuTile(
                                  icon: Icons.description_outlined,
                                  iconColor: const Color(0xFFD97706),
                                  iconBackgroundColor: const Color(0xFFFEF3C7),
                                  title: strings.tr('terms_policy'),
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => PolicyPage(
                                          strings: strings,
                                          supportInfo: _controller.supportInfo,
                                          onLaunchUri: widget.onLaunchUri,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const Divider(
                                  height: 1,
                                  color: AppColors.borderColor,
                                ),
                                ProfileMenuTile(
                                  icon: Icons.folder_outlined,
                                  iconColor: AppColors.textSecondary,
                                  iconBackgroundColor: AppColors.iconBackground,
                                  title: strings.tr('clear_cache'),
                                  trailing: Text(
                                    _controller.formattedCacheSize,
                                    style: AppTextStyles.caption.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  onTap: () => _openClearCacheSheet(strings),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSizes.md),
                          ProfileCard(
                            child: Column(
                              children: [
                                ProfileMenuTile(
                                  icon: Icons.delete_outline_rounded,
                                  iconColor: AppColors.errorColor,
                                  iconBackgroundColor: const Color(0xFFFDECEC),
                                  title: strings.tr('delete_account'),
                                  titleColor: AppColors.errorColor,
                                  onTap: () => _handleDeleteAccount(strings),
                                ),
                                const Divider(
                                  height: 1,
                                  color: AppColors.borderColor,
                                ),
                                ProfileMenuTile(
                                  icon: Icons.logout_rounded,
                                  iconColor: AppColors.textSecondary,
                                  iconBackgroundColor: AppColors.iconBackground,
                                  title: strings.tr('logout'),
                                  onTap: () => _handleLogout(strings),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSizes.lg),
                          Center(
                            child: Text(
                              '${strings.tr('app_version')} ${_controller.appVersion}',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textOnPrimary.withValues(
                                  alpha: 0.55,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}
