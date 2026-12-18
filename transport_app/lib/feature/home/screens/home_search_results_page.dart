import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../models/home_trip.dart';
import '../widgets/home_state_view.dart';
import '../widgets/trip_result_card.dart';

class HomeSearchResultsPage extends StatelessWidget {
  final List<HomeTrip> trips;
  final String originLabel;
  final String destinationLabel;
  final DateTime departureDate;

  const HomeSearchResultsPage({
    super.key,
    required this.trips,
    required this.originLabel,
    required this.destinationLabel,
    required this.departureDate,
  });

  String get _formattedDate {
    final day = departureDate.day.toString().padLeft(2, '0');
    final month = departureDate.month.toString().padLeft(2, '0');
    return '$day-$month-${departureDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Available trips'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.peddingY,
                AppSizes.sm,
                AppSizes.peddingY,
                AppSizes.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$originLabel → $destinationLabel',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.heading3.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formattedDate,
                    style: AppTextStyles.body.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: trips.isEmpty
                  ? const HomeStateView(
                      icon: Icons.directions_bus_outlined,
                      message: 'No trips are available for this search.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSizes.peddingY),
                      itemCount: trips.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSizes.md),
                      itemBuilder: (context, index) {
                        return TripResultCard(
                          trip: trips[index],
                          originLabel: originLabel,
                          destinationLabel: destinationLabel,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
