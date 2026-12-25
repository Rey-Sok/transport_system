import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/pedding.dart';
import '../localization/home_localizations.dart';
import '../models/home_trip.dart';

class TripResultCard extends StatelessWidget {
  final HomeTrip trip;
  final String originLabel;
  final String destinationLabel;
  final VoidCallback? onBookTap;
  final HomeLocalizations strings;

  const TripResultCard({
    super.key,
    required this.trip,
    required this.originLabel,
    required this.destinationLabel,
    this.onBookTap,
    this.strings = const HomeLocalizations(Locale('km')),
  });

  String _formatHourMinute(DateTime value) {
    final local = value.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    return '${hour.toString().padLeft(2, '0')}:$minute';
  }

  String _formatMeridiem(DateTime value) {
    return value.toLocal().hour >= 12 ? 'PM' : 'AM';
  }

  String _formatKhr(int amount) {
    final digits = amount.toString();
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final posFromEnd = digits.length - i;
      if (i > 0 && posFromEnd % 3 == 0) {
        buf.write(',');
      }
      buf.write(digits[i]);
    }
    return '${buf.toString()} ៛';
  }

  @override
  Widget build(BuildContext context) {
    final isVip = trip.isVip;
    final hasSeats = trip.hasAvailableSeats;
    final priceColor = isVip ? AppColors.primaryColor : AppColors.textColor;
    final seatLabel = !hasSeats
        ? strings.tr('sold_out')
        : trip.seatCapacity != null
            ? '${trip.availableSeats}/${trip.seatCapacity} ${strings.tr('seats_unit')}'
            : '${trip.availableSeats} ${strings.tr('seats_unit')}';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _VehicleThumbnail(
                imageUrl: trip.vehicleImage,
                isVip: isVip,
              ),
              const SizedBox(width: AppPadding.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            trip.displayVehicleName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSizes.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.sm,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isVip
                                ? AppColors.timerBackground
                                : const Color(0xFFEEF2FF),
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusSmall,
                            ),
                          ),
                          child: Text(
                            trip.displayClassLabel,
                            style: AppTextStyles.caption.copyWith(
                              color: isVip
                                  ? AppColors.primaryColor
                                  : const Color(0xFF475569),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _FacilitiesRow(trip: trip, strings: strings),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${trip.finalPrice.toStringAsFixed(2)}',
                    style: AppTextStyles.subtitle.copyWith(
                      color: priceColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    _formatKhr(trip.displayPriceKhr),
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppPadding.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: AppPadding.md,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
            ),
            child: Row(
              children: [
                _TimeColumn(
                  time: _formatHourMinute(trip.departureDateTime),
                  meridiem: _formatMeridiem(trip.departureDateTime),
                  location: originLabel,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      children: [
                        Text(
                          trip.formattedDuration,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Row(
                          children: [
                            Container(
                              width: 5,
                              height: 5,
                              decoration: const BoxDecoration(
                                color: AppColors.textSecondary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const Expanded(child: _DashedLine()),
                            const Icon(
                              Icons.send_rounded,
                              size: AppPadding.md,
                              color: AppColors.textSecondary,
                            ),
                            const Expanded(child: _DashedLine()),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: const BoxDecoration(
                                color: AppColors.textSecondary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                        if (trip.stopNote != null &&
                            trip.stopNote!.isNotEmpty) ...[
                          const SizedBox(height: AppSizes.xs),
                          Text(
                            trip.stopNote!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: isVip
                                  ? AppColors.primaryColor
                                  : AppColors.textSecondary,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                _TimeColumn(
                  time: _formatHourMinute(trip.arrivalDateTime),
                  meridiem: _formatMeridiem(trip.arrivalDateTime),
                  location: destinationLabel,
                  alignEnd: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppPadding.md),
          Row(
            children: [
              Container(
                width: AppSizes.sm,
                height: AppSizes.sm,
                decoration: BoxDecoration(
                  color: hasSeats
                      ? AppColors.primaryColor
                      : AppColors.textSecondary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Text(
                  seatLabel,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: hasSeats
                        ? AppColors.primaryColor
                        : AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: hasSeats ? onBookTap : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: hasSeats
                      ? AppColors.primaryColor
                      : AppColors.backgroundColor,
                  disabledBackgroundColor: AppColors.backgroundColor,
                  foregroundColor: AppColors.textOnPrimary,
                  disabledForegroundColor: AppColors.textOnPrimary,
                  elevation: 0,
                  minimumSize: const Size(104, 38),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.peddingY,
                    vertical: AppSizes.sm,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      hasSeats
                          ? strings.tr('book_now')
                          : strings.tr('sold_out'),
                      style: AppTextStyles.button.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (!hasSeats) ...[
                      const SizedBox(width: AppSizes.xs),
                      const Icon(Icons.arrow_forward_rounded, size: 15),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VehicleThumbnail extends StatelessWidget {
  final String? imageUrl;
  final bool isVip;

  const _VehicleThumbnail({
    required this.imageUrl,
    required this.isVip,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: 64,
      height: 54,
      decoration: BoxDecoration(
        color: AppColors.iconBackground,
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      ),
      child: Icon(
        isVip ? Icons.directions_bus_rounded : Icons.airport_shuttle_rounded,
        color: isVip ? AppColors.primaryColor : AppColors.backgroundColor,
        size: 30,
      ),
    );

    final url = imageUrl?.trim();
    if (url == null || url.isEmpty) return fallback;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      child: Image.network(
        url,
        width: 64,
        height: 54,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}

class _FacilitiesRow extends StatelessWidget {
  final HomeTrip trip;
  final HomeLocalizations strings;

  const _FacilitiesRow({required this.trip, required this.strings});

  @override
  Widget build(BuildContext context) {
    final hasRating = trip.rating != null;
    final facilitiesText = trip.facilities.join(' · ');

    if (!hasRating && facilitiesText.isEmpty) {
      return Text(
        trip.isVip
            ? strings.tr('vip_service')
            : strings.tr('standard_service'),
        style: AppTextStyles.caption.copyWith(fontSize: 11),
      );
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSizes.xs,
      runSpacing: 2,
      children: [
        if (hasRating) ...[
          const Icon(
            Icons.star_rounded,
            size: 14,
            color: AppColors.primaryColor,
          ),
          Text(
            trip.rating!.toStringAsFixed(1),
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (trip.reviewCount != null)
            Text(
              '(${trip.reviewCount})',
              style: AppTextStyles.caption.copyWith(fontSize: 11),
            ),
        ],
        if (hasRating && facilitiesText.isNotEmpty)
          Text(
            '•',
            style: AppTextStyles.caption.copyWith(fontSize: 11),
          ),
        if (facilitiesText.isNotEmpty)
          Text(
            facilitiesText,
            style: AppTextStyles.caption.copyWith(fontSize: 11),
          ),
      ],
    );
  }
}

class _TimeColumn extends StatelessWidget {
  final String time;
  final String meridiem;
  final String location;
  final bool alignEnd;

  const _TimeColumn({
    required this.time,
    required this.meridiem,
    required this.location,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: time,
                style: AppTextStyles.body.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextSpan(
                text: ' $meridiem',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          location,
          style: AppTextStyles.caption.copyWith(fontSize: 11),
        ),
      ],
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / 6).floor().clamp(2, 20);
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => Container(
              width: 3,
              height: 1.2,
              color: AppColors.textSecondary.withValues(alpha: 0.6),
            ),
          ),
        );
      },
    );
  }
}
