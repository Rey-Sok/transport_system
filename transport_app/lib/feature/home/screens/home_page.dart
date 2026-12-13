
import 'package:flutter/material.dart';
import 'package:cam_ride/core/constants/app_colors.dart';
import 'package:cam_ride/feature/select_car/models/trip_model.dart';
import 'package:cam_ride/feature/select_car/providers/trip_provider.dart';
import 'package:cam_ride/feature/select_car/screens/select_car.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TripProvider _tripProvider = TripProvider();
  DateTime _departDate = DateTime.now();
  DateTime? _returnDate;
  LocationModel? _selectedOrigin;
  LocationModel? _selectedDestination;

  @override
  void initState() {
    super.initState();
    _tripProvider.addListener(_onTripsChanged);
    _tripProvider.loadLocations();
  }

  void _onTripsChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _tripProvider.removeListener(_onTripsChanged);
    _tripProvider.dispose();
    super.dispose();
  }

  Future<void> _pickLocation({required bool isOrigin}) async {
    final locations = _tripProvider.locations;
    if (locations.isEmpty) {
      await _tripProvider.loadLocations();
    }
    if (!mounted) return;
    final list = _tripProvider.locations;
    final picked = await showModalBottomSheet<LocationModel>(
      context: context,
      backgroundColor: AppColors.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  isOrigin ? 'ជ្រើសរើសទិសដៅចេញដំណើរ' : 'ជ្រើសរើសទិសដៅទៅ',
                  style: AppTextStyles.heading3,
                ),
              ),
              const Divider(height: 1),
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('មិនមានទិន្នន័យទីតាំងទេ'),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final loc = list[index];
                      return ListTile(
                        leading: Icon(
                          isOrigin ? Icons.location_on : Icons.flag_outlined,
                          color: AppColors.primaryColor,
                        ),
                        title: Text(loc.displayName),
                        subtitle: loc.nameKm != null ? Text(loc.name) : null,
                        onTap: () => Navigator.pop(ctx, loc),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        if (isOrigin) {
          _selectedOrigin = picked;
        } else {
          _selectedDestination = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.peddingY,
            vertical: AppSizes.peddingX,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildSearchCard(),
            ],
          ),
        ),
      ),
     
      );
  }

  // -------------| Header | ------------
  Widget _buildHeader() {
    return Row(
      children: [
        const CircleAvatar(
          radius: 26,
          backgroundColor: AppColors.surfaceColor,
          child: Icon(Icons.person, color: AppColors.textSecondary),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'សួស្តី Sok 👋',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: AppSizes.fontLG,
                ),
              ),
              Text(
                'តើអ្នកចង់ធ្វើដំណើរទៅណាដែរថ្ងៃនេះ?',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: AppSizes.fontMD,
                ),
              ),
            ],
          ),
        ),
        Stack(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.notifications_none, color: Colors.white),
            ),
            Positioned(
              right: 12,
              top: 12,
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.primaryColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<DateTime?> _showCalendar({
    required DateTime initialDate,
    required DateTime firstDate,
    DateTime? lastDate,
  }) {
    final today = DateUtils.dateOnly(DateTime.now());
    return showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate.isAfter(DateTime(1800)) ? firstDate : DateTime(1800),
      lastDate: lastDate ?? DateUtils.addMonthsToMonthDate(today, 24),
      builder: (context, child) {
        final theme = Theme.of(context);
        return Center(
          child: Transform.scale(
            scale: 0.9,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Theme(
                data: theme.copyWith(
                  colorScheme: const ColorScheme.light(
                    primary: AppColors.primaryColor,
                    onPrimary: AppColors.textOnPrimary,
                    surface: AppColors.surfaceColor,
                    onSurface: AppColors.textColor,
                  ),
                  datePickerTheme: DatePickerThemeData(
                    backgroundColor: AppColors.surfaceColor,
                    headerBackgroundColor: AppColors.primaryColor,
                    headerForegroundColor: AppColors.textOnPrimary,
                    headerHelpStyle: const TextStyle(
                      color: Colors.white70,
                      fontSize: AppSizes.fontSM,
                    ),
                    headerHeadlineStyle: const TextStyle(
                      color: AppColors.textOnPrimary,
                      fontSize: AppSizes.font2XL,
                      fontWeight: FontWeight.w600,
                    ),
                    weekdayStyle: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppSizes.fontXS,
                      fontWeight: FontWeight.w600,
                    ),
                    dayStyle: const TextStyle(
                      color: AppColors.textColor,
                      fontSize: AppSizes.fontMD,
                      fontWeight: FontWeight.w500,
                    ),
                    dayForegroundColor: WidgetStateProperty.resolveWith((
                      states,
                    ) {
                      if (states.contains(WidgetState.selected) ||
                          states.contains(WidgetState.hovered) ||
                          states.contains(WidgetState.pressed)) {
                        return AppColors.textOnPrimary;
                      }
                      if (states.contains(WidgetState.disabled)) {
                        return AppColors.textSecondary;
                      }
                      return AppColors.textColor;
                    }),
                    dayBackgroundColor: WidgetStateProperty.resolveWith((
                      states,
                    ) {
                      if (states.contains(WidgetState.selected) ||
                          states.contains(WidgetState.hovered) ||
                          states.contains(WidgetState.pressed)) {
                        return AppColors.primaryColor;
                      }
                      return null;
                    }),
                    todayForegroundColor: WidgetStateProperty.resolveWith((
                      states,
                    ) {
                      if (states.contains(WidgetState.selected) ||
                          states.contains(WidgetState.hovered) ||
                          states.contains(WidgetState.pressed)) {
                        return AppColors.textOnPrimary;
                      }
                      return AppColors.primaryColor;
                    }),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.lg),
                    ),
                    cancelButtonStyle: TextButton.styleFrom(
                      foregroundColor: AppColors.primaryColor,
                    ),
                    confirmButtonStyle: TextButton.styleFrom(
                      foregroundColor: AppColors.primaryColor,
                    ),
                  ),
                ),
                child: child!,
              ),
            ),
          ),
        );
      },
    );
  }

  // Format date as dd-MM-yyyy
  String _formatDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.year}';
  }

  Widget _buildSearchCard() {
    return Container(
      padding: EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(AppSizes.lg),
      ),
      child: Column(
        children: [
          // From
          InkWell(
            onTap: () => _pickLocation(isOrigin: true),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: AppSizes.md),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 28,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Text(
                      _selectedOrigin?.displayName ?? 'ទិសដៅពី',
                      style: AppTextStyles.body.copyWith(
                        fontWeight: _selectedOrigin != null
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: AppColors.borderColor),

          // To
          InkWell(
            onTap: () => _pickLocation(isOrigin: false),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: AppSizes.md),
              child: Row(
                children: [
                  Icon(
                    Icons.flag_outlined,
                    size: 28,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Text(
                      _selectedDestination?.displayName ?? 'ទិសដៅទៅ',
                      style: AppTextStyles.body.copyWith(
                        fontWeight: _selectedDestination != null
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: AppColors.borderColor),
          SizedBox(height: AppSizes.md),

          // Dates
          IntrinsicHeight(
            child: Row(
              children: [
                // Depart
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final picked = await _showCalendar(
                        initialDate: _departDate,
                        firstDate: DateTime(1800),
                      );
                      if (picked != null) {
                        setState(() {
                          _departDate = picked;
                          // return date can't be before depart date
                          if (_returnDate != null &&
                              _returnDate!.isBefore(picked)) {
                            _returnDate = null;
                          }
                        });
                      }
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSizes.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ថ្ងៃចេញដំណើរ', style: AppTextStyles.label),
                          SizedBox(height: AppSizes.sm),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 20,
                                color: AppColors.textSecondary,
                              ),
                              SizedBox(width: AppSizes.sm),
                              Text(
                                _formatDate(_departDate),
                                style: AppTextStyles.body.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                VerticalDivider(width: 1, color: AppColors.borderColor),

                // Return
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final picked = await _showCalendar(
                        initialDate: _returnDate ?? _departDate,
                        firstDate: _departDate,
                      );
                      if (picked != null) setState(() => _returnDate = picked);
                    },
                    child: Padding(
                      padding: EdgeInsets.only(left: AppSizes.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ថ្ងៃមកវិញ', style: AppTextStyles.label),
                          SizedBox(height: AppSizes.sm),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 20,
                                color: AppColors.textSecondary,
                              ),
                              SizedBox(width: AppSizes.sm),
                              Flexible(
                                child: _returnDate == null
                                    ? Text(
                                        'ជ្រើសរើសថ្ងៃ',
                                        style: AppTextStyles.accent,
                                      )
                                    : Text(
                                        _formatDate(_returnDate!),
                                        style: AppTextStyles.body.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSizes.md),
          Divider(height: 1, color: AppColors.borderColor),
          SizedBox(height: AppSizes.md),

          // Search button
          Container(
            width: double.infinity,
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSizes.md),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TripListPage(
                      originId: _selectedOrigin?.locationId,
                      destinationId: _selectedDestination?.locationId,
                      originLabel: _selectedOrigin?.displayName,
                      destinationLabel: _selectedDestination?.displayName,
                      departDate: _departDate,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.search, size: 22),
              label: Text('ស្វែងរក', style: AppTextStyles.button),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: AppColors.textOnPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.md),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
