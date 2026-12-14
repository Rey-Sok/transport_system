import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

class TicketDetailPage extends StatelessWidget {
  final Map<String, String> ticket;

  const TicketDetailPage({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    final route = (ticket['route'] ?? '').split(' ➔ ');
    final departure = route.isNotEmpty ? route.first : '';
    final arrival = route.length > 1 ? route.last : '';
    final departureTime = ticket['departure_time'] ?? ticket['time'] ?? '';
    final arrivalTime = ticket['arrival_time'] ?? ticket['time'] ?? '';
    final duration = ticket['duration'] ?? '';
    final departureStation = ticket['departure_station'] ?? departure;
    final departureAddress = ticket['departure_address'] ?? 'មិនមានអាសយដ្ឋាន';
    final arrivalStation = ticket['arrival_station'] ?? arrival;
    final arrivalAddress = ticket['arrival_address'] ?? 'មិនមានអាសយដ្ឋាន';
    final status = ticket['status'] ?? 'paid';
    final statusText = status == 'paid' ? 'បានបង់លុយ' : 'កំពុងរង់ចាំ';
    final statusColor = status == 'paid'
        ? const Color(0xFF059669)
        : const Color(0xFFCA8A04);
    final statusBackground = status == 'paid'
        ? const Color(0xFFECFDF5)
        : const Color(0xFFFFFBEB);
    final ticketNumber = ticket['ticket_number'] ?? '';
    final phone = ticket['phone'] ?? '';
    final qrData =
        ticket['qr_code'] ??
        'TICKET:$ticketNumber|ROUTE:${ticket['route'] ?? ''}|'
            'DATE:${ticket['date'] ?? ''}|SEATS:${ticket['seats'] ?? ''}';

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // ពណ៌ខៀវងងឹតខាងលើ[cite: 15]
      body: SafeArea(
        child: Column(
          children: [
            // Header ខាងលើ[cite: 15]
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'សំបុត្រអេឡិចត្រូនិច',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 40), // តុល្យភាពប៊ូតុងថយក្រោយ
                ],
              ),
            ),

            // មាតិកាខាងក្រោម[cite: 15, 16]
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
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // កាតបង្ហាញម៉ោង និងទីតាំង[cite: 15]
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
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      departureTime,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      departure,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  children: [
                                    Text(
                                      duration,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: const BoxDecoration(
                                            color: Colors.grey,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        Container(
                                          width: 40,
                                          height: 1,
                                          color: Colors.grey.shade300,
                                        ),
                                        const Icon(
                                          Icons.arrow_forward,
                                          size: 14,
                                          color: Colors.grey,
                                        ),
                                        Container(
                                          width: 40,
                                          height: 1,
                                          color: Colors.grey.shade300,
                                        ),
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: const BoxDecoration(
                                            color: Colors.grey,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    const Text(
                                      'មិនឈប់សម្រាក',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      arrivalTime,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      arrival,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton.icon(
                                  onPressed: () => _showLocationModal(
                                    context,
                                    departureStation,
                                    departureAddress,
                                  ),
                                  icon: const Icon(
                                    Icons.location_on,
                                    size: 14,
                                    color: Color(0xFFEA580C),
                                  ),
                                  label: const Text(
                                    'មើលផែនទី',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFFEA580C),
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    backgroundColor: const Color(0xFFFFF7ED),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () => _showLocationModal(
                                    context,
                                    arrivalStation,
                                    arrivalAddress,
                                  ),
                                  icon: const Icon(
                                    Icons.location_on,
                                    size: 14,
                                    color: Color(0xFFEA580C),
                                  ),
                                  label: const Text(
                                    'មើលផែនទី',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFFEA580C),
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    backgroundColor: const Color(0xFFFFF7ED),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // កាតព័ត៌មានសំបុត្រលម្អិត[cite: 15]
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          children: [
                            _buildDetailRow(
                              'ថ្ងៃចេញដំណើរ',
                              ticket['date'] ?? '',
                            ),
                            const Divider(height: 20),
                            _buildDetailRow('សំបុត្រ', ticketNumber),
                            const Divider(height: 20),
                            _buildDetailRow('លេខទូរស័ព្ទ', phone),
                            const Divider(height: 20),
                            _buildDetailRow(
                              'កៅអី',
                              ticket['seats'] ?? '',
                              valueColor: const Color(0xFF0F172A),
                              isBadge: true,
                            ),
                            const Divider(height: 20),
                            _buildDetailRow(
                              'តម្លៃ',
                              ticket['price'] ?? '',
                              valueColor: const Color(0xFFEA580C),
                            ),
                            const Divider(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Status',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusBackground,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        status == 'paid'
                                            ? Icons.check
                                            : Icons.schedule,
                                        size: 12,
                                        color: statusColor,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        statusText,
                                        style: TextStyle(
                                          color: statusColor,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // កាតបង្ហាញ QR Code សម្រាប់ស្កេនឡើងរថយន្ត[cite: 15]
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: QrImageView(
                                data: qrData,
                                size: 140,
                                backgroundColor: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'ស្កេន QR ក្នុងពេលឡើងរយន្ត • Scan to Board',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ប៊ូតុងរក្សាទុក ឬចែករំលែកសំបុត្រ[cite: 15]
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F172A),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () async {
                            await SharePlus.instance.share(
                              ShareParams(
                                subject: 'សំបុត្រធ្វើដំណើរ',
                                text:
                                    'លេខសំបុត្រ: $ticketNumber\n'
                                    'ថ្ងៃ: ${ticket['date'] ?? ''}\n'
                                    'ម៉ោង: $departureTime\n'
                                    'ផ្លូវ: ${ticket['route'] ?? ''}\n'
                                    'កៅអី: ${ticket['seats'] ?? ''}\n'
                                    'តម្លៃ: ${ticket['price'] ?? ''}',
                              ),
                            );
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.share, color: Colors.white, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'ចែករំលែកសំបុត្រ',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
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
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    Color? valueColor,
    bool isBadge = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        isBadge
            ? Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              )
            : Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: valueColor ?? Colors.black87,
                ),
              ),
      ],
    );
  }

  // មុខងារបង្ហាញ Modal ទីតាំងចំណតឡាន ស្របតាមរូបភាពទី ៣[cite: 16]
  void _showLocationModal(
    BuildContext context,
    String stationName,
    String address,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        height: 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'ទីតាំងចំណតឡាន',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stationName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    address,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  color: Colors.grey.shade800,
                  child: const Center(
                    child: Text(
                      'ផែនទីបង្ហាញទីតាំង (Google Map View)',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
