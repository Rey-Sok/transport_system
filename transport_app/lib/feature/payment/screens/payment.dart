import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cam_ride/feature/booking/models/booking_model.dart';
import 'package:cam_ride/feature/payment/models/payment_model.dart';
import 'package:cam_ride/feature/payment/providers/payment_provider.dart';
import 'package:cam_ride/feature/ticket/screens/ticket.dart';

class PaymentPage extends StatefulWidget {
  final BookingModel? booking;

  const PaymentPage({super.key, this.booking});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final PaymentProvider _paymentProvider = PaymentProvider();
  String selectedPaymentMethod = 'ABA';
  bool isPaymentSuccessful = false;
  PaymentResultModel? _completedPayment;

  @override
  void initState() {
    super.initState();
    _paymentProvider.addListener(_onChanged);
    _loadMethods();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadMethods() async {
    await _paymentProvider.loadPaymentMethods();
    if (mounted) {
      final filtered = _paymentProvider.methods
          .where((m) => !m.code.toUpperCase().contains('ACLEDA'))
          .toList();
      if (filtered.isNotEmpty) {
        setState(() {
          selectedPaymentMethod = filtered.first.code;
        });
      }
    }
  }

  @override
  void dispose() {
    _paymentProvider.removeListener(_onChanged);
    _paymentProvider.dispose();
    super.dispose();
  }

  String _formatKhr(double usd) {
    final khr = (usd * 4100).round();
    final str = khr.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
    return '$str ៛';
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final ampm = local.hour >= 12 ? 'PM' : 'AM';
    return '${hour12.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')} $ampm';
  }

  String _formatDuration(DateTime dep, DateTime arr) {
    final mins = arr.difference(dep).inMinutes;
    final h = mins ~/ 60;
    final m = mins % 60;
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  Future<void> _onPayPressed() async {
    final booking = widget.booking;
    if (booking == null) return;

    final qrResult = await _paymentProvider.generateQr(booking.bookingId);
    if (!mounted || qrResult == null) return;

    final verified = await showDialog<PaymentResultModel>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'ស្កេន ABA KHQR ដើម្បីទូទាត់',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (qrResult.qrString != null && qrResult.qrString!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: QrImageView(
                    data: qrResult.qrString!,
                    version: QrVersions.auto,
                    size: 200,
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                '\$${booking.totalAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFEA580C),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ref: ${qrResult.payment.transactionRef}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('បោះបង់'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEA580C),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final result = await _paymentProvider
                    .verifyPayment(qrResult.payment.transactionRef);
                if (!ctx.mounted) return;
                if (result != null &&
                    (result.paymentStatus.toLowerCase() == 'completed' ||
                        result.paymentStatus.toLowerCase() == 'paid')) {
                  Navigator.pop(ctx, result);
                }
              },
              child: const Text('ផ្ទៀងផ្ទាត់ការទូទាត់'),
            ),
          ],
        );
      },
    );

    if (!mounted || verified == null) return;
    setState(() {
      _completedPayment = verified;
      isPaymentSuccessful = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // ពណ៌ខៀវងងឹតខាងលើ[cite: 12, 13]
      body: SafeArea(
        child: Column(
          children: [
            // ផ្នែក Header ខាងលើ (មានសញ្ញា X ចាកចេញ)[cite: 12, 13]
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 22,
                    ),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ],
              ),
            ),

            // មាតិកាខាងក្រោម (ប្តូររវាងទំព័រជ្រើសរើស និងទំព័រជោគជ័យ)[cite: 12, 13]
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: isPaymentSuccessful
                    ? _buildSuccessView()
                    : _buildPaymentSelectionView(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ១. ទំព័រជ្រើសរើសមធ្យោបាយទូទាត់ (Payment Method Selection)[cite: 12]
  Widget _buildPaymentSelectionView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ជ្រើសរើសការទូទាត់',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'សូមជ្រើសរើសវិធីសាស្ត្រទូទាត់ដែលមានសុវត្ថិភាព',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 20),

                if (_paymentProvider.methods
                    .where((m) => !m.code.toUpperCase().contains('ACLEDA'))
                    .isNotEmpty)
                  ..._paymentProvider.methods
                      .where((m) => !m.code.toUpperCase().contains('ACLEDA'))
                      .map((method) {
                    final isAba = method.code.toUpperCase().contains('ABA');
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildPaymentOptionCard(
                        id: method.code,
                        title: method.name,
                        subtitle: isAba
                            ? 'បង់ប្រាក់តាមកម្មវិធីធនាគារជាតិ KHQR'
                            : 'បង់ប្រាក់តាមរយៈ ${method.name}',
                        logoColor: isAba
                            ? const Color(0xFFE53935)
                            : const Color(0xFF1E3A8A),
                        logoText: isAba
                            ? 'KHQR'
                            : method.code
                                .substring(0, method.code.length.clamp(0, 4))
                                .toUpperCase(),
                      ),
                    );
                  })
                else ...[
                  _buildPaymentOptionCard(
                    id: 'ABA',
                    title: 'ABA KHQR',
                    subtitle: 'បង់ប្រាក់តាមកម្មវិធីធនាគារជាតិ KHQR',
                    logoColor: const Color(0xFFE53935),
                    logoText: 'KHQR',
                  ),
                ],
              ],
            ),
          ),
        ),

        // ផ្នែកបាត៖ បង្ហាញតម្លៃសរុប និងប៊ូតុងបង់ប្រាក់
        Container(
          padding: const EdgeInsets.all(20),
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
                  Expanded(
                    child: Text(
                      widget.booking != null
                          ? 'វិក្កយបត្រ ${widget.booking!.bookingCode} ៖ ${widget.booking!.originDisplay} → ${widget.booking!.destinationDisplay}'
                          : 'វិក្កយបត្រ',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'ទឹកប្រាក់សរុប',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '\$${(widget.booking?.totalAmount ?? 0).toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFEA580C),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '= ${_formatKhr(widget.booking?.totalAmount ?? 0)}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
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
                  onPressed: widget.booking == null ? null : _onPayPressed,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        'បង់ប្រាក់',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Widget សម្រាប់កាតជ្រើសរើសធនាគារ[cite: 12]
  Widget _buildPaymentOptionCard({
    required String id,
    required String title,
    required String subtitle,
    required Color logoColor,
    required String logoText,
  }) {
    bool isSelected = selectedPaymentMethod == id;

    return GestureDetector(
      onTap: () => setState(() => selectedPaymentMethod = id),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFFEA580C) : Colors.grey.shade200,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: logoColor,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(
                logoText,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected
                  ? const Color(0xFFEA580C)
                  : Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  // ២. ទំព័របង្ហាញការទូទាត់ជោគជ័យ (Payment Success View)[cite: 13]
  Widget _buildSuccessView() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // រូបសញ្ញា Check ពណ៌បៃតងធំ[cite: 13]
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF10B981),
                      width: 3,
                    ),
                    color: Colors.white,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.check,
                      color: Color(0xFF10B981),
                      size: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'ការទូទាត់បានជោគជ័យ!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'សំបុត្រធ្វើដំណើររបស់អ្នកត្រូវបានបញ្ជូនាជោគជ័យ និងមានសុវត្ថិភាព',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 20),

                // កាតព័ត៌មានសំបុត្រដែលបានកក់[cite: 13]
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?w=300&auto=format&fit=crop&q=60',
                                  width: 40,
                                  height: 40,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.booking?.vehicleType ?? 'CamRide Express',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _completedPayment?.transactionRef ??
                                        widget.booking?.bookingCode ??
                                        '',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'បានទូទាត់',
                              style: TextStyle(
                                color: Color(0xFF059669),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Divider(height: 1),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.booking?.departureDatetime != null
                                    ? _formatTime(widget.booking!.departureDatetime!)
                                    : '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                widget.booking?.originDisplay ?? '',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                widget.booking?.departureDatetime != null &&
                                        widget.booking?.arrivalDatetime != null
                                    ? _formatDuration(
                                        widget.booking!.departureDatetime!,
                                        widget.booking!.arrivalDatetime!,
                                      )
                                    : '',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward,
                                size: 14,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                widget.booking?.arrivalDatetime != null
                                    ? _formatTime(widget.booking!.arrivalDatetime!)
                                    : '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                widget.booking?.destinationDisplay ?? '',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Divider(height: 1, color: Color(0xFFE5E7EB)),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'លេខកៅអី (Seat)',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          Text(
                            widget.booking?.seats
                                    .map((s) => s.seatNumber)
                                    .join(', ') ??
                                '',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'ប្រភេទរថយន្ត (Coach)',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          Text(
                            '${widget.booking?.vehicleType ?? ''} (${widget.booking?.vehicleClass ?? ''})',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'វិធីសាស្ត្រទូទាត់',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          Text(
                            selectedPaymentMethod,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'ទឹកប្រាក់សរុប (Total)',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          Text(
                            '\$${(widget.booking?.totalAmount ?? 0).toStringAsFixed(2)} = ${_formatKhr(widget.booking?.totalAmount ?? 0)}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFEA580C),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // សារព្រមាន (Warning box)[cite: 13]
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFEF3C7)),
                  ),
                  child: Row(
                    children: const [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Color(0xFFD97706),
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'សូមមេត្តាអញ្ជើញមកដល់ស្ថានីយចេញដំណើរយ៉ាងតិច ៣០ នាទី មុនពេលពេលវេលាចេញដំណើរ។',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // ប៊ូតុងខាងក្រោមនៅទំព័រជោគជ័យ[cite: 13]
        Container(
          padding: const EdgeInsets.all(20),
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
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TicketPage(),
                      ),
                    );
                  },
                  child: const Text(
                    'មើលសំបុត្ររបស់ខ្ញុំ',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.home_outlined,
                        size: 18,
                        color: Color(0xFF0F172A),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'ត្រឡប់ទៅទំព័រដើម',
                        style: TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
