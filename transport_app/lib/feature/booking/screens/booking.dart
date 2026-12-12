import 'package:flutter/material.dart';
import 'package:cam_ride/core/storage/token.dart';
import 'package:cam_ride/core/widgets/app_alert.dart';
import 'package:cam_ride/feature/booking/models/booking_model.dart';
import 'package:cam_ride/feature/booking/providers/booking_provider.dart';
import 'package:cam_ride/feature/payment/screens/payment.dart';
import 'package:cam_ride/feature/select_car/models/trip_model.dart';
import 'package:cam_ride/feature/select_car/providers/trip_provider.dart';

class SelectCarPage extends StatefulWidget {
  final TripSummaryModel? trip;

  const SelectCarPage({super.key, this.trip});

  @override
  State<SelectCarPage> createState() => _SelectCarPageState();
}

class _SelectCarPageState extends State<SelectCarPage> {
  final TripProvider _tripProvider = TripProvider();
  final BookingProvider _bookingProvider = BookingProvider();
  final Set<int> _selectedSeatIds = {};

  @override
  void initState() {
    super.initState();
    _tripProvider.addListener(_onChanged);
    if (widget.trip != null) {
      _tripProvider.loadTripDetail(
        widget.trip!.tripId,
        fallbackSummary: widget.trip,
      );
    }
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _tripProvider.removeListener(_onChanged);
    _tripProvider.dispose();
    _bookingProvider.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    final d = dt.toLocal();
    return '${d.day.toString().padLeft(2, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.year}';
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final ampm = local.hour >= 12 ? 'PM' : 'AM';
    return '${hour12.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')} $ampm';
  }

  Future<void> _onContinuePressed() async {
    if (_selectedSeatIds.isEmpty) {
      AppAlert.warning('សូមជ្រើសរើសកៅអី');
      return;
    }

    final token = await TokenStorage.getAccessToken();
    if (!mounted) return;
    if (token == null || token.isEmpty) {
      AppAlert.warning('សូមចូលប្រើប្រាស់ជាមុនសិន');
      Navigator.pushNamed(context, '/login');
      return;
    }

    final trip = _tripProvider.selectedTripDetail?.trip ?? widget.trip;
    if (trip == null) return;

    final stops = _tripProvider.selectedTripDetail?.stops ?? [];
    final boardingStopId = stops.isNotEmpty ? stops.first.stopId : null;
    final dropoffStopId = stops.length > 1 ? stops.last.stopId : null;

    final created = await _bookingProvider.createBooking(
      CreateBookingRequest(
        tripId: trip.tripId,
        seatIds: _selectedSeatIds.toList(),
        boardingStopId: boardingStopId,
        dropoffStopId: dropoffStopId,
      ),
    );

    if (!mounted || created == null) return;
    final enrichedBooking = created.copyWithTripInfo(
      originName: trip.originName,
      originNameKm: trip.originNameKm,
      destinationName: trip.destinationName,
      destinationNameKm: trip.destinationNameKm,
      vehicleType: trip.vehicleType,
      vehicleClass: trip.vehicleClass,
      departureDatetime: trip.departureDatetime,
      arrivalDatetime: trip.arrivalDatetime,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentPage(booking: enrichedBooking),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final detail = _tripProvider.selectedTripDetail;
    final trip = detail?.trip ?? widget.trip;
    final seats = detail?.seats ?? [];

    final routeTitle = trip != null
        ? '${trip.originDisplay} → ${trip.destinationDisplay}'
        : 'ជ្រើសរើសកៅអី';
    final dateTitle =
        trip != null ? _formatDate(trip.departureDatetime) : '';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(
                top: 50, left: 16, right: 16, bottom: 20),
            color: const Color(0xFF0F172A),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () => Navigator.maybePop(context),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        routeTitle,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (dateTitle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          dateTitle,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _tripProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (trip != null) _buildTripSummaryCard(trip),
                        const SizedBox(height: 24),
                        const Text(
                          'ជ្រើសរើសកៅអី',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildLegendItem(
                                'ទំនេរ', Colors.white, Colors.grey.shade300),
                            _buildLegendItem(
                                'មិនទំនេរ',
                                const Color(0xFFEF2323),
                                const Color(0xFFDC2626)),
                            _buildLegendItem(
                                'បានជ្រើស',
                                const Color(0xFF1E2978),
                                const Color(0xFF1E2978)),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _buildSeatMap(seats),
                      ],
                    ),
                  ),
          ),
          if (_selectedSeatIds.isNotEmpty && trip != null)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_selectedSeatIds.length} កៅអី',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                        ),
                      ),
                      Text(
                        '\$${(trip.finalPrice * _selectedSeatIds.length).toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFEA580C),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEA580C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      onPressed: _onContinuePressed,
                      child: const Text(
                        'បន្ត',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTripSummaryCard(TripSummaryModel trip) {
    final depParts = _formatTime(trip.departureDatetime).split(' ');
    final arrParts = _formatTime(trip.arrivalDatetime).split(' ');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: trip.image != null && trip.image!.isNotEmpty
                    ? Image.network(
                        trip.image!,
                        width: 75,
                        height: 75,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _busPlaceholder(),
                      )
                    : _busPlaceholder(),
              ),
              Positioned(
                top: 6,
                left: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    trip.vehicleClass.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1D4ED8),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip.vehicleType,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      depParts[0],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      ' ${depParts.length > 1 ? depParts[1] : ''}',
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(Icons.arrow_forward,
                          size: 12, color: Colors.grey),
                    ),
                    Text(
                      arrParts[0],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      ' ${arrParts.length > 1 ? arrParts[1] : ''}',
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '\$${trip.finalPrice.toStringAsFixed(2)} / កៅអី',
                  style: const TextStyle(
                    color: Color(0xFFEA580C),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _busPlaceholder() {
    return Container(
      width: 75,
      height: 75,
      color: const Color(0xFFE2E8F0),
      child: const Icon(Icons.directions_bus, color: Color(0xFF64748B)),
    );
  }

  Widget _buildSeatMap(List<TripSeatModel> seats) {
    if (seats.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Center(
          child: Text('មិនមានទិន្នន័យកៅអីសម្រាប់ជើងនេះទេ'),
        ),
      );
    }

    final rowsMap = <int, List<TripSeatModel>>{};
    for (final seat in seats) {
      rowsMap.putIfAbsent(seat.seatRow, () => []).add(seat);
    }
    final sortedRows = rowsMap.keys.toList()..sort();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Icon(
                Icons.donut_small_outlined,
                size: 36,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
          ...sortedRows.map((rowIndex) {
            final rowSeats = rowsMap[rowIndex]!
              ..sort((a, b) => a.seatColumn.compareTo(b.seatColumn));
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: rowSeats.map(_buildSeatWidget).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color bgColor, Color borderColor) {
    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor, width: 1.5),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF475569),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSeatWidget(TripSeatModel seat) {
    final bool isUnavailable = !seat.isAvailable;
    final bool isSelected = _selectedSeatIds.contains(seat.seatId);

    Color seatColor = Colors.white;
    Color borderColor = Colors.grey.shade300;
    if (isUnavailable) {
      seatColor = const Color(0xFFEF2323);
      borderColor = const Color(0xFFDC2626);
    } else if (isSelected) {
      seatColor = const Color(0xFF1E2978);
      borderColor = const Color(0xFF1E2978);
    }

    return GestureDetector(
      onTap: isUnavailable
          ? null
          : () {
              setState(() {
                if (isSelected) {
                  _selectedSeatIds.remove(seat.seatId);
                } else {
                  _selectedSeatIds.add(seat.seatId);
                }
              });
            },
      child: SizedBox(
        width: 56,
        child: Column(
          children: [
            SizedBox(
              width: 44,
              height: 44,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 34,
                    height: 38,
                    decoration: BoxDecoration(
                      color: seatColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: borderColor, width: 1.5),
                    ),
                  ),
                  Positioned(
                    left: 2,
                    bottom: 4,
                    child: Container(
                      width: 5,
                      height: 22,
                      decoration: BoxDecoration(
                        color: seatColor,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: borderColor, width: 1.2),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 2,
                    bottom: 4,
                    child: Container(
                      width: 5,
                      height: 22,
                      decoration: BoxDecoration(
                        color: seatColor,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: borderColor, width: 1.2),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 2,
                    child: Container(
                      width: 30,
                      height: 8,
                      decoration: BoxDecoration(
                        color: seatColor,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: borderColor, width: 1.2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              seat.seatNumber,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isSelected
                    ? const Color(0xFF1E2978)
                    : const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
