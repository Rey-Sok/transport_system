import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/pedding.dart';
import '../controllers/home_controller.dart';
import '../controllers/home_search_validator.dart';
import '../localization/home_localizations.dart';
import '../models/home_location.dart';
import '../widgets/home_location_picker.dart';
import '../widgets/home_search_card.dart';
import '../../profile/data/models/passenger_profile.dart';
import '../../profile/data/models/support_info.dart';
import '../../profile/data/repositories/api_profile_repository.dart';
import '../../profile/data/services/profile_api_client.dart';
import '../../profile/data/services/profile_local_avatar_storage.dart';
import '../../profile/data/services/profile_token_storage.dart';
import '../../profile/state/profile_controller.dart';
import 'home_search_results_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomeController _controller;
  late final HomeLocaleController _localeController;
  late final ApiProfileRepository _profileRepository;
  DateTime _departDate = DateUtils.dateOnly(DateTime.now());
  HomeLocation? _selectedOrigin;
  HomeLocation? _selectedDestination;
  HomeSearchValidationError? _validationError;
  PassengerProfile? _profile;
  String? _profileError;
  bool _isLoadingProfile = false;
  int _profileRequestId = 0;

  @override
  void initState() {
    super.initState();
    _controller = HomeController()..addListener(_onControllerChanged);
    _localeController = HomeLocaleController()
      ..addListener(_onControllerChanged)
      ..loadSavedLocale();
    final tokenStorage = const SecureProfileTokenStorage();
    _profileRepository = ApiProfileRepository(
      apiClient: ProfileApiClient(tokenStorage: tokenStorage),
      tokenStorage: tokenStorage,
    );
    _controller.loadLocations();
    ProfileController.profileUpdates.addListener(_onProfileUpdated);
    _loadProfile();
  }

  void _onProfileUpdated() {
    final latest = ProfileController.latestProfile;
    if (latest != null && mounted) {
      setState(() {
        _profile = latest;
        _profileError = null;
      });
      return;
    }
    _loadProfile();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadProfile() async {
    final requestId = ++_profileRequestId;
    setState(() {
      _isLoadingProfile = true;
      _profileError = null;
    });

    try {
      var profile = await _profileRepository.fetchProfile();
      if (profile.profileImage == null || profile.profileImage!.isEmpty) {
        final localAvatar = await const LocalProfileAvatarStorage()
            .getSavedAvatarPath(profile.passengerId);
        if (localAvatar != null && localAvatar.isNotEmpty) {
          profile = profile.copyWith(profileImage: localAvatar);
        }
      }
      if (!mounted || requestId != _profileRequestId) return;
      setState(() => _profile = profile);
    } on ProfileApiException catch (error) {
      if (!mounted || requestId != _profileRequestId) return;
      setState(() => _profileError = error.message);
    } catch (error) {
      if (!mounted || requestId != _profileRequestId) return;
      setState(() => _profileError = 'Unable to load profile: $error');
    } finally {
      if (mounted && requestId == _profileRequestId) {
        setState(() => _isLoadingProfile = false);
      }
    }
  }

  @override
  void dispose() {
    ProfileController.profileUpdates.removeListener(_onProfileUpdated);
    _localeController.removeListener(_onControllerChanged);
    _localeController.dispose();
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickLocation({required bool isOrigin}) async {
    final selected = await showModalBottomSheet<HomeLocation>(
      context: context,
      backgroundColor: AppColors.surfaceColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusLarge),
        ),
      ),
      builder: (sheetContext) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: HomeLocationPicker(
                title: isOrigin
                    ? _localeController.strings.tr('origin_hint')
                    : _localeController.strings.tr('destination_hint'),
                strings: _localeController.strings,
                selectedLocationId: isOrigin
                    ? _selectedOrigin?.locationId
                    : _selectedDestination?.locationId,
                state: _controller.state,
                onSelected: (location) => Navigator.pop(sheetContext, location),
                onRetry: _controller.retryLocations,
              ),
            );
          },
        );
      },
    );

    if (selected == null || !mounted) return;
    setState(() {
      if (isOrigin) {
        _selectedOrigin = selected;
      } else {
        _selectedDestination = selected;
      }
      _validationError = null;
    });
  }

  void _swapLocations() {
    setState(() {
      final temp = _selectedOrigin;
      _selectedOrigin = _selectedDestination;
      _selectedDestination = temp;
      _validationError = null;
    });
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _departDate,
      firstDate: today,
      lastDate: DateUtils.addMonthsToMonthDate(today, 24),
      builder: (context, child) {
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryColor,
              onPrimary: AppColors.textOnPrimary,
              surface: AppColors.surfaceColor,
              onSurface: AppColors.textColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null || !mounted) return;
    setState(() {
      _departDate = DateUtils.dateOnly(picked);
      _validationError = null;
    });
  }

  Future<void> _search() async {
    final validationError = HomeSearchValidator.validate(
      originId: _selectedOrigin?.locationId,
      destinationId: _selectedDestination?.locationId,
      departureDate: _departDate,
    );

    if (validationError != null) {
      setState(() => _validationError = validationError);
      return;
    }

    setState(() => _validationError = null);
    final origin = _selectedOrigin!;
    final destination = _selectedDestination!;
    final success = await _controller.searchTrips(
      originId: origin.locationId,
      destinationId: destination.locationId,
      departureDate: _departDate,
    );

    if (!mounted || !success) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HomeSearchResultsPage(
          trips: _controller.state.trips,
          originLabel: origin.displayName,
          destinationLabel: destination.displayName,
          departureDate: _departDate,
          strings: _localeController.strings,
        ),
      ),
    );
  }

  String? get _errorMessage {
    final strings = _localeController.strings;
    final validationError = _validationError;
    if (validationError != null) {
      return switch (validationError) {
        HomeSearchValidationError.originRequired =>
          strings.tr('err_origin_required'),
        HomeSearchValidationError.destinationRequired =>
          strings.tr('err_destination_required'),
        HomeSearchValidationError.sameLocation =>
          strings.tr('err_same_location'),
        HomeSearchValidationError.departureDateRequired =>
          strings.tr('err_date_required'),
      };
    }
    if (_controller.state.searchStatus == HomeLoadStatus.error) {
      return _controller.state.searchError;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final state = _controller.state;
    final strings = _localeController.strings;
    return Listener(
      onPointerDown: (_) => _localeController.loadSavedLocale(),
      child: Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.peddingY,
            vertical: AppSizes.peddingX,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(strings),
              const SizedBox(height: 20),
              HomeSearchCard(
                origin: _selectedOrigin,
                destination: _selectedDestination,
                departureDate: _departDate,
                isSearching: state.searchStatus == HomeLoadStatus.loading,
                errorMessage: _errorMessage,
                onOriginTap: () => _pickLocation(isOrigin: true),
                onDestinationTap: () => _pickLocation(isOrigin: false),
                onSwap: _swapLocations,
                onDateTap: _pickDate,
                onSearch: _search,
                strings: strings,
              ),
              const SizedBox(height: 22),
              _buildPopularLocations(strings),
              const SizedBox(height: 22),
              _buildPromotionBanner(strings),
              const SizedBox(height: 22),
              _buildHelpSection(strings),
            ],
          ),
        ),
      ),
    ),
    );
  }

  Future<void> _launchSupportUri(Uri uri) async {
    var launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint('HomePage failed to launch $uri: $e');
      launched = false;
    }
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_localeController.strings.tr('cannot_open_link')),
        ),
      );
    }
  }

  void _showComingSoon() {
    if (!mounted) return;
    final strings = _localeController.strings;
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(strings.tr('coming_soon')),
          content: Text(strings.tr('coming_soon')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPopularLocations(HomeLocalizations strings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            strings.tr('popular_locations'),
            style: AppTextStyles.body.copyWith(
              color: AppColors.textOnPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: AppPadding.md),
        Row(
          children: [
            Expanded(
              child: _PopularLocationCard(
                title: strings.tr('siem_reap'),
                subtitle: '15\$ - 100\$',
                actionLabel: strings.tr('book_ticket'),
                icon: Icons.temple_buddhist_outlined,
                gradient: const [Color(0xFFFFB36B), Color(0xFFC96A29)],
                onTap: _showComingSoon,
              ),
            ),
            const SizedBox(width: AppPadding.md),
            Expanded(
              child: _PopularLocationCard(
                title: strings.tr('sihanoukville'),
                subtitle: '25\$ - 100\$',
                actionLabel: strings.tr('book_ticket'),
                icon: Icons.waves_rounded,
                gradient: const [Color(0xFF80CBE7), Color(0xFF397CA0)],
                onTap: _showComingSoon,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPromotionBanner(HomeLocalizations strings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            strings.tr('products_promotions'),
            style: AppTextStyles.body.copyWith(
              color: AppColors.textOnPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: AppPadding.md),
        GestureDetector(
          onTap: _showComingSoon,
          child: Container(
            width: double.infinity,
            height: 150,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF26384A), Color(0xFFE56D28)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(AppSizes.md),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned(
                  left: AppSizes.peddingY,
                  top: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CamRide',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textOnPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSizes.sm),
                      Text(
                        'TRANSPORT\nAGENCY',
                        style: AppTextStyles.heading2.copyWith(
                          color: AppColors.textOnPrimary,
                          fontSize: 22,
                          height: 0.95,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const Positioned(
                  right: AppSizes.peddingY,
                  bottom: AppSizes.peddingY,
                  child: Icon(
                    Icons.local_shipping_rounded,
                    size: 82,
                    color: AppColors.textOnPrimary,
                  ),
                ),
                Positioned(
                  right: AppPadding.md,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor,
                      borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                    ),
                    child: Text(
                      'ORDER NOW',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textOnPrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHelpSection(HomeLocalizations strings) {
    final supportInfo = SupportInfo.placeholder();
    final phoneUri = Uri(
      scheme: 'tel',
      path: supportInfo.phoneNumber.replaceAll(' ', ''),
    );

    return Column(
      children: [
        Text(
          strings.tr('need_help'),
          style: AppTextStyles.body.copyWith(
            color: AppColors.textOnPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppPadding.md),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: AppSizes.peddingY),
          decoration: BoxDecoration(
            color: AppColors.surfaceColor,
            borderRadius: BorderRadius.circular(AppSizes.md),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _HelpItem(
                icon: Icons.chat_bubble_rounded,
                label: 'Messenger',
                color: const Color(0xFFB84FFF),
                onTap: () =>
                    _launchSupportUri(Uri.parse(supportInfo.messengerUrl)),
              ),
              _HelpItem(
                icon: Icons.phone_rounded,
                label: 'Call',
                color: const Color(0xFF3692F4),
                onTap: () => _launchSupportUri(phoneUri),
              ),
              _HelpItem(
                icon: Icons.send_rounded,
                label: 'Telegram',
                color: const Color(0xFF2799D8),
                onTap: () =>
                    _launchSupportUri(Uri.parse(supportInfo.telegramUrl)),
              ),
              _HelpItem(
                icon: Icons.email_rounded,
                label: 'Email',
                color: const Color(0xFFE05A5A),
                onTap: () => _launchSupportUri(
                  Uri(scheme: 'mailto', path: 'support@camride.com'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppPadding.md),
        Container(
          width: double.infinity,
          height: 76,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceColor,
            borderRadius: BorderRadius.circular(AppSizes.md),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.phone_in_talk_rounded,
                color: AppColors.primaryColor,
                size: 28,
              ),
              const SizedBox(width: AppPadding.md),
              Expanded(
                child: Text(
                  supportInfo.phoneNumber,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _PhoneAction(
                label: strings.tr('book_ticket'),
                onTap: () => _launchSupportUri(phoneUri),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(HomeLocalizations strings) {
    final profile = _profile;
    final profileName = profile == null
        ? null
        : '${profile.lastName} ${profile.firstName}'.trim();
    final displayName = profileName == null || profileName.isEmpty
        ? (_isLoadingProfile
            ? strings.tr('loading')
            : strings.tr('greeting_fallback'))
        : '$profileName 👋';
    final profileImage = _profile?.profileImage?.trim();

    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
            color: AppColors.surfaceColor,
            shape: BoxShape.circle,
          ),
          child: ClipOval(child: _buildHeaderAvatar(profileImage)),
        ),
        const SizedBox(width: AppPadding.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName,
                style: AppTextStyles.subtitle.copyWith(
                  color: AppColors.textOnPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              GestureDetector(
                onTap: _profileError == null ? null : _loadProfile,
                child: Text(
                  _profileError != null
                      ? strings.tr('profile_load_error')
                      : strings.tr('where_to_today'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: _profileError != null
                        ? const Color(0xFFFFC2A8)
                        : AppColors.textOnPrimary.withValues(alpha: 0.7),
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF172A44),
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          ),
          child: Icon(
            Icons.notifications_none_rounded,
            color: AppColors.textOnPrimary.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderAvatar(String? profileImage) {
    const fallbackIcon = ColoredBox(
      color: AppColors.iconBackground,
      child: Center(
        child: Icon(
          Icons.person_rounded,
          color: AppColors.textSecondary,
          size: 28,
        ),
      ),
    );

    if (profileImage != null && profileImage.isNotEmpty) {
      if (profileImage.startsWith('http://') ||
          profileImage.startsWith('https://')) {
        return Image.network(
          profileImage,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallbackIcon,
        );
      }
      final file = File(profileImage);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallbackIcon,
        );
      }
    }
    return fallbackIcon;
  }
}

class _PopularLocationCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String actionLabel;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback? onTap;

  const _PopularLocationCard({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.icon,
    required this.gradient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 118,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
          borderRadius: BorderRadius.circular(AppSizes.md),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 10,
              top: AppSizes.sm,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.sm,
                  vertical: AppSizes.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  title,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textOnPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Positioned(
              right: -8,
              top: 34,
              child: Icon(
                icon,
                color: AppColors.textOnPrimary.withValues(alpha: 0.24),
                size: 86,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 38,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppPadding.md),
                color: AppColors.surfaceColor,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        subtitle,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primaryColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.sm,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.primaryColor),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        actionLabel,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primaryColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _HelpItem({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: AppSizes.xs),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 23),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                fontSize: 11,
                color: AppColors.textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhoneAction extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _PhoneAction({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: AppPadding.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.primaryColor,
          borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
        ),
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textOnPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
