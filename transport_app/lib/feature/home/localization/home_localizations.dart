import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Home-module-scoped localization strings ('km' and 'en').
///
/// Reads the persisted language code (`camride_profile_locale`) from
/// [SharedPreferences] so Home stays in sync without modifying shared files.
class HomeLocalizations {
  final Locale locale;

  const HomeLocalizations(this.locale);

  String get languageCode => locale.languageCode;

  String tr(String key) {
    return _values[languageCode]?[key] ?? _en[key] ?? key;
  }

  static bool hasSameKeys() {
    return _km.keys.toSet().containsAll(_en.keys) &&
        _en.keys.toSet().containsAll(_km.keys);
  }

  static const Map<String, Map<String, String>> _values = {
    'km': _km,
    'en': _en,
  };

  static const Map<String, String> _en = {
    'loading': 'Loading...',
    'greeting_fallback': 'Hello!',
    'profile_load_error': 'Unable to load profile · Tap to retry',
    'where_to_today': 'Where would you like to go today?',
    'origin_label': 'Origin',
    'origin_hint': 'Select origin',
    'destination_label': 'Destination',
    'destination_hint': 'Select destination',
    'depart_date': 'Departure date',
    'searching': 'Searching...',
    'search': 'Search',
    'err_origin_required': 'Please select an origin.',
    'err_destination_required': 'Please select a destination.',
    'err_same_location': 'Origin and destination must be different.',
    'err_date_required': 'Please select a departure date.',
    'search_location_hint': 'Search location...',
    'loading_locations': 'Loading locations...',
    'unable_load_locations': 'Unable to load locations.',
    'retry': 'Retry',
    'no_locations': 'No locations are available.',
    'refresh': 'Refresh',
    'no_matching_locations': 'No matching locations found.',
    'coming_soon': 'Coming soon!',
    'popular_locations': 'Popular Locations',
    'siem_reap': 'Siem Reap',
    'sihanoukville': 'Sihanoukville',
    'book_ticket': 'Book Now',
    'products_promotions': 'Products & Promotions',
    'need_help': 'Need help?',
    'cannot_open_link': 'Unable to open this link on your device',
    'all_trips': 'All Trips',
    'vip': 'VIP',
    'normal': 'Normal',
    'trip_singular': 'trip',
    'trip_plural': 'trips',
    'available_suffix': 'available',
    'no_trips_available': 'No trips are available for this search.',
    'sold_out': 'Full',
    'seats_unit': 'seats',
    'book_now': 'Book',
    'vip_service': 'VIP Service',
    'standard_service': 'Standard Service',
  };

  static const Map<String, String> _km = {
    'loading': 'កំពុងផ្ទុក...',
    'greeting_fallback': 'សួស្តី!',
    'profile_load_error': 'មិនអាចផ្ទុកព័ត៌មានគណនីបាន · ចុចដើម្បីព្យាយាមម្ដងទៀត',
    'where_to_today': 'តើអ្នកចង់ទៅណាថ្ងៃនេះ?',
    'origin_label': 'ទីតាំងដើម',
    'origin_hint': 'ជ្រើសរើសទីតាំងដើម',
    'destination_label': 'ទីតាំងទៅ',
    'destination_hint': 'ជ្រើសរើសទីតាំងទៅ',
    'depart_date': 'ថ្ងៃចេញដំណើរ',
    'searching': 'កំពុងស្វែងរក...',
    'search': 'ស្វែងរក',
    'err_origin_required': 'សូមជ្រើសរើសទីតាំងដើម។',
    'err_destination_required': 'សូមជ្រើសរើសទីតាំងទៅ។',
    'err_same_location': 'ទីតាំងដើម និងទីតាំងទៅត្រូវតែខុសគ្នា។',
    'err_date_required': 'សូមជ្រើសរើសថ្ងៃចេញដំណើរ។',
    'search_location_hint': 'ស្វែងរកទីតាំង...',
    'loading_locations': 'កំពុងផ្ទុកទីតាំង...',
    'unable_load_locations': 'មិនអាចផ្ទុកទីតាំងបានទេ។',
    'retry': 'ព្យាយាមម្តងទៀត',
    'no_locations': 'មិនមានទីតាំងទេ។',
    'refresh': 'ផ្ទុកឡើងវិញ',
    'no_matching_locations': 'រកមិនឃើញទីតាំងដែលត្រូវគ្នាទេ។',
    'coming_soon': 'មុខងារនេះនឹងមកដល់ឆាប់ៗនេះ!',
    'popular_locations': 'ទីតាំងពេញនិយម',
    'siem_reap': 'សៀមរាប',
    'sihanoukville': 'ព្រះសីហនុ',
    'book_ticket': 'កក់សំបុត្រ',
    'products_promotions': 'ផលិតផល & ប្រូម៉ូសិន',
    'need_help': 'ត្រូវការជំនួយ?',
    'cannot_open_link': 'មិនអាចបើកតំណភ្ជាប់នេះនៅលើឧបករណ៍របស់អ្នកបានទេ',
    'all_trips': 'ទាំងអស់',
    'vip': 'VIP',
    'normal': 'ធម្មតា',
    'trip_singular': 'ជើង',
    'trip_plural': 'ជើង',
    'available_suffix': 'មានកៅអី',
    'no_trips_available': 'មិនមានជើងធ្វើដំណើរសម្រាប់ការស្វែងរកនេះទេ។',
    'sold_out': 'ពេញ',
    'seats_unit': 'កៅអី',
    'book_now': 'កក់ឥឡូវ',
    'vip_service': 'សេវាកម្ម VIP',
    'standard_service': 'សេវាកម្មធម្មតា',
  };
}

/// Manages the active locale for the Home module.
class HomeLocaleController extends ChangeNotifier {
  static const String _prefsKey = 'camride_profile_locale';

  Locale _locale;

  HomeLocaleController({Locale initialLocale = const Locale('km')})
      : _locale = initialLocale;

  Locale get locale => _locale;
  String get languageCode => _locale.languageCode;
  HomeLocalizations get strings => HomeLocalizations(_locale);

  Future<void> loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefsKey);
      if ((saved == 'km' || saved == 'en') && saved != _locale.languageCode) {
        _locale = Locale(saved!);
        notifyListeners();
      }
    } catch (_) {
      // Ignore storage errors in environments without platform channels.
    }
  }

  void setLocale(Locale newLocale) {
    if (newLocale.languageCode != 'km' && newLocale.languageCode != 'en') {
      return;
    }
    if (_locale.languageCode == newLocale.languageCode) return;
    _locale = Locale(newLocale.languageCode);
    notifyListeners();
    _persistLocale(newLocale.languageCode);
  }

  Future<void> _persistLocale(String code) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, code);
    } catch (_) {
      // Ignore storage errors in environments without platform channels.
    }
  }
}
