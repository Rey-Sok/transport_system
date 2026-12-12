import 'package:flutter/material.dart';
import 'package:cam_ride/feature/booking/screens/booking.dart';
import 'package:cam_ride/feature/select_car/models/trip_model.dart';
import 'package:cam_ride/feature/select_car/providers/trip_provider.dart';

class TripListPage extends StatefulWidget {
  final int? originId;
  final int? destinationId;
  final String? originLabel;
  final String? destinationLabel;
  final DateTime? departDate;

  const TripListPage({
    super.key,
    this.originId,
    this.destinationId,
    this.originLabel,
    this.destinationLabel,
    this.departDate,
  });

  @override
  State<TripListPage> createState() => _TripListPageState();
}

class _TripListPageState extends State<TripListPage> {
  final TripProvider _tripProvider = TripProvider();
  int selectedFilterIndex = 0; // 0: All Trips, 1: VIP, 2: Normal

  @override
  void initState() {
    super.initState();
    _tripProvider.addListener(_onChanged);
    _loadTrips();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _tripProvider.removeListener(_onChanged);
    _tripProvider.dispose();
    super.dispose();
  }

  Future<void> _loadTrips() async {
    String? dateParam;
    if (widget.departDate != null) {
      final d = widget.departDate!;
      dateParam =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }
    await _tripProvider.searchTrips(
      originId: widget.originId,
      destinationId: widget.destinationId,
      date: dateParam,
      originLabel: widget.originLabel,
      destinationLabel: widget.destinationLabel,
    );
  }

  String _formatHeaderDate() {
    final d = widget.departDate ?? DateTime.now();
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

  @override
  Widget build(BuildContext context) {
    List<TripSummaryModel> filteredTrips = _tripProvider.trips;
    if (selectedFilterIndex == 1) {
      filteredTrips = filteredTrips.where((t) => t.isVip).toList();
    } else if (selectedFilterIndex == 2) {
      filteredTrips = filteredTrips.where((t) => !t.isVip).toList();
    }

    final routeTitle =
        '${widget.originLabel ?? 'ទាំងអស់'} → ${widget.destinationLabel ?? 'ទាំងអស់'}';

    return Scaffold(
      body: Column(
        children: [
          Container(
            padding:
                const EdgeInsets.only(top: 50, left: 16, right: 16, bottom: 20),
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios,
                          color: Colors.white, size: 20),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        routeTitle,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 40),
                  child: Text(
                    _formatHeaderDate(),
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildFilterChip('All Trips', 0, isRed: true),
                    const SizedBox(width: 10),
                    _buildFilterChip('VIP', 1),
                    const SizedBox(width: 10),
                    _buildFilterChip('Normal', 2),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${filteredTrips.length} trips available',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          Expanded(
            child: _tripProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadTrips,
                    child: filteredTrips.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: 80),
                              Center(
                                child: Text(
                                  _tripProvider.errorMessage ??
                                      'មិនមានជើងដំណើរសម្រាប់ថ្ងៃនេះទេ',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: filteredTrips.length,
                            itemBuilder: (context, index) {
                              return _buildTripCard(filteredTrips[index]);
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int index, {bool isRed = false}) {
    final bool isSelected = selectedFilterIndex == index;
    return GestureDetector(
      onTap: () => setState(() => selectedFilterIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isRed ? const Color(0xFFEF4444) : const Color(0xFFE2E8F0))
              : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? (isRed ? Colors.white : Colors.black87)
                : Colors.white70,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildTripCard(TripSummaryModel trip) {
    final bool isAvailable = trip.isAvailable;
    final depTimeParts = _formatTime(trip.departureDatetime).split(' ');
    final arrTimeParts = _formatTime(trip.arrivalDatetime).split(' ');
    final amenities = trip.facilities.isNotEmpty
        ? trip.facilities.join(' • ')
        : 'Wi-Fi • USB';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: trip.image != null && trip.image!.isNotEmpty
                    ? Image.network(
                        trip.image!,
                        width: 55,
                        height: 55,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _busPlaceholder(),
                      )
                    : _busPlaceholder(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            trip.vehicleType,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: trip.isVip
                                ? const Color(0xFFDBEAFE)
                                : const Color(0xFFE2E8F0),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            trip.vehicleClass.toUpperCase(),
                            style: TextStyle(
                              color: trip.isVip
                                  ? const Color(0xFF1D4ED8)
                                  : const Color(0xFF475569),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          trip.licensePlate,
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w500),
                        ),
                        const Text(' • ',
                            style: TextStyle(color: Colors.grey, fontSize: 12)),
                        Expanded(
                          child: Text(
                            amenities,
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 11),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${trip.finalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Color(0xFFEA580C),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    trip.priceKhrFormatted,
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${depTimeParts[0]} ',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.black,
                            ),
                          ),
                          TextSpan(
                            text: depTimeParts.length > 1 ? depTimeParts[1] : '',
                            style: const TextStyle(
                                fontSize: 10, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(trip.originDisplay,
                        style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
                const Spacer(),
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      Text(
                        trip.durationFormatted,
                        style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                  color: Colors.grey, shape: BoxShape.circle)),
                          Expanded(
                              child: Container(
                                  height: 1, color: Colors.grey.shade400)),
                          const Icon(Icons.directions_bus,
                              size: 14, color: Colors.grey),
                          Expanded(
                              child: Container(
                                  height: 1, color: Colors.grey.shade400)),
                          Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                  color: Colors.grey, shape: BoxShape.circle)),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${arrTimeParts[0]} ',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.black,
                            ),
                          ),
                          TextSpan(
                            text: arrTimeParts.length > 1 ? arrTimeParts[1] : '',
                            style: const TextStyle(
                                fontSize: 10, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(trip.destinationDisplay,
                        style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: isAvailable ? Colors.orange : Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isAvailable
                        ? '${trip.availableSeats}/${trip.totalSeats} កៅអី'
                        : 'ពេញ',
                    style: TextStyle(
                      color: isAvailable ? Colors.orange[800] : Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              isAvailable
                  ? ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEA580C),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SelectCarPage(trip: trip),
                          ),
                        );
                      },
                      child: const Text('កក់ឥឡូវ',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    )
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 0,
                      ),
                      onPressed: null,
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('ពេញ',
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold)),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward, size: 14),
                        ],
                      ),
                    ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _busPlaceholder() {
    return Container(
      width: 55,
      height: 55,
      color: const Color(0xFFE2E8F0),
      child: const Icon(Icons.directions_bus, color: Color(0xFF64748B)),
    );
  }
}
