import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../models/home_trip.dart';

class TripResultCard extends StatelessWidget {
  final HomeTrip trip;
  final String originLabel;
  final String destinationLabel;

  const TripResultCard({
    super.key,
    required this.trip,
    required this.originLabel,
    required this.destinationLabel,
  });

  String _formatTime(DateTime value) {
    final local = value.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final suffix = local.hour >= 12 ? 'PM' : 'AM';
    return '${hour.toString().padLeft(2, '0')}:$minute $suffix';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$originLabel → $destinationLabel',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: trip.isVip
                      ? const Color(0xFFDBEAFE)
                      : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  trip.vehicleClass.toUpperCase(),
                  style: TextStyle(
                    color: trip.isVip
                        ? const Color(0xFF1D4ED8)
                        : const Color(0xFF475569),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _TimeBlock(
                  label: 'Departure',
                  time: _formatTime(trip.departureDateTime),
                ),
              ),
              const Icon(
                Icons.arrow_forward,
                color: AppColors.textSecondary,
              ),
              Expanded(
                child: _TimeBlock(
                  label: 'Arrival',
                  time: _formatTime(trip.arrivalDateTime),
                  alignEnd: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  trip.hasAvailableSeats
                      ? '${trip.availableSeats} seats available'
                      : 'Sold out',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: trip.hasAvailableSeats
                        ? AppColors.successColor
                        : AppColors.errorColor,
                  ),
                ),
              ),
              Text(
                '\$${trip.finalPrice.toStringAsFixed(2)}',
                style: AppTextStyles.heading3.copyWith(
                  color: AppColors.primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeBlock extends StatelessWidget {
  final String label;
  final String time;
  final bool alignEnd;

  const _TimeBlock({
    required this.label,
    required this.time,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 4),
        Text(
          time,
          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
