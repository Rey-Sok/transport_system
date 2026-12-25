import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../localization/home_localizations.dart';
import '../models/home_trip.dart';
import '../widgets/home_state_view.dart';
import '../widgets/trip_result_card.dart';

enum _TripClassFilter { all, vip, normal }

class HomeSearchResultsPage extends StatefulWidget {
  final List<HomeTrip> trips;
  final String originLabel;
  final String destinationLabel;
  final DateTime departureDate;
  final HomeLocalizations strings;

  const HomeSearchResultsPage({
    super.key,
    required this.trips,
    required this.originLabel,
    required this.destinationLabel,
    required this.departureDate,
    this.strings = const HomeLocalizations(Locale('km')),
  });

  @override
  State<HomeSearchResultsPage> createState() => _HomeSearchResultsPageState();
}

class _HomeSearchResultsPageState extends State<HomeSearchResultsPage> {
  _TripClassFilter _selectedFilter = _TripClassFilter.all;

  String get _formattedDate {
    final day = widget.departureDate.day.toString().padLeft(2, '0');
    final month = widget.departureDate.month.toString().padLeft(2, '0');
    return '$day-$month-${widget.departureDate.year}';
  }

  List<HomeTrip> get _filteredTrips {
    return switch (_selectedFilter) {
      _TripClassFilter.all => widget.trips,
      _TripClassFilter.vip => widget.trips.where((t) => t.isVip).toList(),
      _TripClassFilter.normal => widget.trips.where((t) => !t.isVip).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredTrips;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.sm,
                AppSizes.sm,
                AppSizes.md,
                14,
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
                  const SizedBox(width: AppSizes.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.originLabel} → ${widget.destinationLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.subtitle.copyWith(
                            color: AppColors.textOnPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formattedDate,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textOnPrimary.withValues(
                              alpha: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                color: AppColors.iconBackground,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.md,
                        AppSizes.md,
                        AppSizes.md,
                        AppSizes.sm,
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChipPill(
                              label: widget.strings.tr('all_trips'),
                              selected: _selectedFilter == _TripClassFilter.all,
                              selectedColor: const Color(0xFFDC2626),
                              onTap: () => setState(
                                () => _selectedFilter = _TripClassFilter.all,
                              ),
                            ),
                            const SizedBox(width: 10),
                            _FilterChipPill(
                              label: widget.strings.tr('vip'),
                              leadingDotColor: AppColors.primaryColor,
                              selected: _selectedFilter == _TripClassFilter.vip,
                              selectedColor: AppColors.primaryColor,
                              onTap: () => setState(
                                () => _selectedFilter = _TripClassFilter.vip,
                              ),
                            ),
                            const SizedBox(width: 10),
                            _FilterChipPill(
                              label: widget.strings.tr('normal'),
                              selected:
                                  _selectedFilter == _TripClassFilter.normal,
                              selectedColor: AppColors.backgroundColor,
                              onTap: () => setState(
                                () => _selectedFilter = _TripClassFilter.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.md,
                        vertical: AppSizes.xs,
                      ),
                      child: Text(
                        '${filtered.length} ${filtered.length == 1 ? widget.strings.tr('trip_singular') : widget.strings.tr('trip_plural')} ${widget.strings.tr('available_suffix')}',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? HomeStateView(
                              icon: Icons.directions_bus_outlined,
                              message: widget.strings.tr('no_trips_available'),
                            )
                          : SafeArea(
                              top: false,
                              child: ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  AppSizes.md,
                                  AppSizes.sm,
                                  AppSizes.md,
                                  AppSizes.lg,
                                ),
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: AppSizes.md),
                                itemBuilder: (context, index) {
                                  return TripResultCard(
                                    trip: filtered[index],
                                    originLabel: widget.originLabel,
                                    destinationLabel: widget.destinationLabel,
                                    strings: widget.strings,
                                  );
                                },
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

class _FilterChipPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color selectedColor;
  final Color? leadingDotColor;
  final VoidCallback onTap;

  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.selectedColor,
    this.leadingDotColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md,
          vertical: AppSizes.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? selectedColor : AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
          border: Border.all(
            color: selected ? selectedColor : AppColors.borderColor,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingDotColor != null && !selected) ...[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: leadingDotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: selected
                    ? AppColors.textOnPrimary
                    : AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
