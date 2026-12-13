/// Support contact details and office info displayed in Contact Us.
class SupportInfo {
  final String phoneNumber;
  final String telegramHandle;
  final String telegramUrl;
  final String messengerName;
  final String messengerUrl;
  final String workingHoursKm;
  final String workingHoursEn;
  final String headOfficeKm;
  final String headOfficeEn;
  final bool isPlaceholder;

  const SupportInfo({
    required this.phoneNumber,
    required this.telegramHandle,
    required this.telegramUrl,
    required this.messengerName,
    required this.messengerUrl,
    required this.workingHoursKm,
    required this.workingHoursEn,
    required this.headOfficeKm,
    required this.headOfficeEn,
    this.isPlaceholder = true,
  });

  /// Placeholder support details until confirmed by CamRide.
  factory SupportInfo.placeholder() {
    return const SupportInfo(
      phoneNumber: '012 345 678',
      telegramHandle: '@CamRideSupport_KH',
      telegramUrl: 'https://t.me/CamRideSupport_KH',
      messengerName: 'CamRide Cambodia Official',
      messengerUrl: 'https://m.me/CamRideCambodiaOfficial',
      workingHoursKm: 'ច័ន្ទ - អាទិត្យ (8:00 ព្រឹក - 9:00 យប់)',
      workingHoursEn: 'Mon - Sun (8:00 AM - 9:00 PM)',
      headOfficeKm:
          'អគារ Vattanac Capital មហាវិថីព្រះមុនីវង្ស សង្កាត់វត្តភ្នំ រាជធានីភ្នំពេញ (ទិន្នន័យគំរូ)',
      headOfficeEn:
          'Vattanac Capital Tower, Preah Monivong Blvd, Wat Phnom, Phnom Penh (Placeholder)',
      isPlaceholder: true,
    );
  }

  factory SupportInfo.fromJson(Map<String, dynamic> json) {
    final fallback = SupportInfo.placeholder();
    return SupportInfo(
      phoneNumber: (json['phoneNumber'] as String?) ?? fallback.phoneNumber,
      telegramHandle:
          (json['telegramHandle'] as String?) ?? fallback.telegramHandle,
      telegramUrl: (json['telegramUrl'] as String?) ?? fallback.telegramUrl,
      messengerName:
          (json['messengerName'] as String?) ?? fallback.messengerName,
      messengerUrl: (json['messengerUrl'] as String?) ?? fallback.messengerUrl,
      workingHoursKm:
          (json['workingHoursKm'] as String?) ?? fallback.workingHoursKm,
      workingHoursEn:
          (json['workingHoursEn'] as String?) ?? fallback.workingHoursEn,
      headOfficeKm: (json['headOfficeKm'] as String?) ?? fallback.headOfficeKm,
      headOfficeEn: (json['headOfficeEn'] as String?) ?? fallback.headOfficeEn,
      isPlaceholder: (json['isPlaceholder'] as bool?) ?? false,
    );
  }
}
