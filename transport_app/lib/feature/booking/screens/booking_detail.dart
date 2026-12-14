import 'package:flutter/material.dart';
import 'package:cam_ride/core/storage/token.dart';
import 'package:cam_ride/core/widgets/app_alert.dart';
import 'package:cam_ride/feature/booking/models/booking_model.dart';
import 'package:cam_ride/feature/booking/providers/booking_provider.dart';
import 'package:cam_ride/feature/payment/screens/payment.dart';
import 'package:cam_ride/feature/select_car/models/trip_model.dart';

class BookingDetailPage extends StatefulWidget {
  final TripSummaryModel trip;
  final List<TripSeatModel> selectedSeats;
  final List<RouteStopModel> stops;

  const BookingDetailPage({
    super.key,
    required this.trip,
    required this.selectedSeats,
    this.stops = const [],
  });

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage> {
  final BookingProvider _bookingProvider = BookingProvider();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String _selectedGender = 'MALE';
  String _selectedNationality = 'ខ្មែរ (Cambodian)';

  static const List<String> _nationalities = [
    'ខ្មែរ (Cambodian)',
    'បរទេស (Foreigner)',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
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

  String _formatKhr(double usd) {
    final khr = (usd * 4100).round();
    final str = khr.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
    return '$str ៛';
  }

  Future<void> _onConfirmBooking() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty) {
      AppAlert.warning('សូមបញ្ចូលឈ្មោះអ្នកដំណើរ');
      return;
    }
    if (phone.isEmpty) {
      AppAlert.warning('សូមបញ្ចូលលេខទូរស័ព្ទ');
      return;
    }

    final token = await TokenStorage.getAccessToken();
    if (!mounted) return;
    if (token == null || token.isEmpty) {
      AppAlert.warning('សូមចូលប្រើប្រាស់ជាមុនសិន');
      Navigator.pushNamed(context, '/login');
      return;
    }

    final boardingStopId =
        widget.stops.isNotEmpty ? widget.stops.first.stopId : null;
    final dropoffStopId =
        widget.stops.length > 1 ? widget.stops.last.stopId : null;

    final created = await _bookingProvider.createBooking(
      CreateBookingRequest(
        tripId: widget.trip.tripId,
        seatIds: widget.selectedSeats.map((s) => s.seatId).toList(),
        boardingStopId: boardingStopId,
        dropoffStopId: dropoffStopId,
      ),
    );

    if (!mounted || created == null) return;
    final enriched = created.copyWithTripInfo(
      originName: widget.trip.originName,
      originNameKm: widget.trip.originNameKm,
      destinationName: widget.trip.destinationName,
      destinationNameKm: widget.trip.destinationNameKm,
      vehicleType: widget.trip.vehicleType,
      vehicleClass: widget.trip.vehicleClass,
      departureDatetime: widget.trip.departureDatetime,
      arrivalDatetime: widget.trip.arrivalDatetime,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentPage(booking: enriched),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    final seatLabel =
        widget.selectedSeats.map((s) => s.seatNumber).join(', ');
    final totalUsd = trip.finalPrice * widget.selectedSeats.length;

    final boardingStop = widget.stops.isNotEmpty ? widget.stops.first : null;
    final dropoffStop = widget.stops.length > 1 ? widget.stops.last : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.only(
              top: 50,
              left: 8,
              right: 16,
              bottom: 18,
            ),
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
                const SizedBox(width: 4),
                const Text(
                  'ព័ត៌មានកក់សំបុត្រ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildTripInfoCard(
                    trip: trip,
                    seatLabel: seatLabel,
                    boardingStop: boardingStop,
                    dropoffStop: dropoffStop,
                  ),
                  const SizedBox(height: 16),
                  _buildPassengerInfoCard(),
                ],
              ),
            ),
          ),

          // Bottom Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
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
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'តម្លៃសរុប',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '\$${totalUsd.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _formatKhr(totalUsd),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEA580C),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    onPressed: _onConfirmBooking,
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'បញ្ជាក់ការកក់',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, size: 18),
                      ],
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

  Widget _buildTripInfoCard({
    required TripSummaryModel trip,
    required String seatLabel,
    RouteStopModel? boardingStop,
    RouteStopModel? dropoffStop,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: trip.image != null && trip.image!.isNotEmpty
                    ? Image.network(
                        trip.image!,
                        width: 46,
                        height: 46,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _busPlaceholder(),
                      )
                    : _busPlaceholder(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip.vehicleType,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_formatDate(trip.departureDatetime)} • ${trip.originDisplay} → ${trip.destinationDisplay}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'កៅអីលេខ $seatLabel',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF334155),
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),
          _buildTimelinePoint(
            label: 'ចេញដំណើរ',
            time: _formatTime(trip.departureDatetime),
            stationName: boardingStop?.stopName ?? trip.originDisplay,
            address: boardingStop?.address ?? trip.originDisplay,
            showLineBelow: true,
          ),
          _buildTimelinePoint(
            label: 'គោលដៅ',
            time: _formatTime(trip.arrivalDatetime),
            stationName: dropoffStop?.stopName ?? trip.destinationDisplay,
            address: dropoffStop?.address ?? trip.destinationDisplay,
            showLineBelow: false,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.access_time, size: 14, color: Colors.grey),
                  const SizedBox(width: 6),
                  Text(
                    'រយៈពេលធ្វើដំណើរ ${trip.durationFormatted}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              Text(
                trip.vehicleClass.toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimelinePoint({
    required String label,
    required String time,
    required String stationName,
    required String address,
    required bool showLineBelow,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 3),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFEA580C),
                    width: 2.5,
                  ),
                  color: Colors.white,
                ),
              ),
              if (showLineBelow)
                Expanded(
                  child: Container(
                    width: 1.5,
                    color: Colors.grey.shade300,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: showLineBelow ? 16 : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '$label • ',
                              style: const TextStyle(
                                color: Color(0xFFEA580C),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextSpan(
                              text: time,
                              style: const TextStyle(
                                color: Color(0xFF0F172A),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Row(
                        children: [
                          Icon(
                            Icons.map_outlined,
                            size: 13,
                            color: Color(0xFFEA580C),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'មើលផែនទី',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFFEA580C),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stationName,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    address,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPassengerInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ព័ត៌មានអ្នកដំណើរ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 16),

          // Name
          _buildRequiredLabel('ឈ្មោះ'),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: _fieldDecoration('បញ្ចូលឈ្មោះ'),
          ),
          const SizedBox(height: 14),

          // Phone
          _buildRequiredLabel('លេខទូរស័ព្ទ'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: const Text(
                    '🇰🇭 +855',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      hintText: '012 889 900',
                      hintStyle: TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Gender
          const Text(
            'ភេទ',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildGenderButton('MALE', '♂ ប្រុស'),
              const SizedBox(width: 8),
              _buildGenderButton('FEMALE', '♀ ស្រី'),
              const SizedBox(width: 8),
              _buildGenderButton('OTHER', '⚥ ផ្សេងៗ'),
            ],
          ),
          const SizedBox(height: 14),

          // Nationality
          const Text(
            'សញ្ជាតិ',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedNationality,
            decoration: _fieldDecoration('ជ្រើសរើសសញ្ជាតិ'),
            items: _nationalities
                .map((n) => DropdownMenuItem(value: n, child: Text(n)))
                .toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedNationality = val);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRequiredLabel(String label) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF334155),
            ),
          ),
          const TextSpan(
            text: '*',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFFEA580C),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF0F172A)),
      ),
    );
  }

  Widget _buildGenderButton(String value, String label) {
    final isSelected = _selectedGender == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedGender = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF0F172A) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF0F172A)
                  : Colors.grey.shade300,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF334155),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _busPlaceholder() {
    return Container(
      width: 46,
      height: 46,
      color: const Color(0xFFE2E8F0),
      child: const Icon(Icons.directions_bus, color: Color(0xFF64748B)),
    );
  }
}
