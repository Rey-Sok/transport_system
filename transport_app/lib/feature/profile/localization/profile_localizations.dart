import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Profile-module-scoped localization strings ('km' and 'en').
///
/// NOTE: Per team isolation agreement, this temporarily scopes language
/// switching to the Profile module without modifying `app.dart` or shared
/// `app/localization/` files. It can be merged into `AppLocalizations` later.
class ProfileLocalizations {
  final Locale locale;

  const ProfileLocalizations(this.locale);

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
    'cancel': 'Cancel',
    'confirm': 'OK',
    'profile_greeting': 'Hello',
    'profile_subtitle': 'Manage and configure your account info',
    'edit_profile': 'Edit Profile',
    'edit_profile_subtitle': 'Update name, phone number, and photo',
    'settings': 'Settings',
    'language': 'Language',
    'language_badge': 'English (EN)',
    'contact_us': 'Contact Us',
    'terms_policy': 'Terms & Policy',
    'clear_cache': 'Clear Cache',
    'delete_account': 'Delete Account',
    'logout': 'Logout',
    'app_version': 'App Version',
    'tap_to_change_photo': 'Tap to change profile photo',
    'choose_photo_source': 'Choose Photo Source',
    'camera': 'Camera',
    'gallery': 'Gallery',
    'last_name': 'Last Name',
    'first_name': 'First Name',
    'gender': 'Gender',
    'gender_male': 'Male',
    'gender_female': 'Female',
    'gender_other': 'Other',
    'date_of_birth': 'Date of Birth',
    'select_birth_date': 'Select date of birth',
    'nationality': 'Nationality',
    'nationality_hint': 'Enter nationality',
    'phone_number': 'Phone Number',
    'email': 'Email',
    'email_social_locked': 'Managed by social sign-in',
    'password': 'Password',
    'change_password': 'Change Password',
    'save_changes': 'Save Changes',
    'profile_updated': 'Profile updated successfully',
    'discard_changes_title': 'Discard changes?',
    'discard_changes_message': 'You have unsaved changes. Are you sure you want to leave?',
    'discard': 'Discard',
    'keep_editing': 'Keep Editing',
    'field_required': 'This field is required',
    'invalid_email': 'Please enter a valid email address',
    'invalid_phone': 'Please enter a valid phone number',
    'change_password_title': 'Change Password',
    'change_password_subtitle': 'Enter your current password and choose a new password.',
    'current_password': 'Current Password',
    'new_password': 'New Password',
    'confirm_new_password': 'Confirm New Password',
    'update_password': 'Update Password',
    'password_updated': 'Password updated successfully',
    'password_min_length': 'Password must be at least 8 characters',
    'password_mismatch': 'Passwords do not match',
    'password_same_as_current': 'New password must be different from current password',
    'change_language': 'Change Language',
    'change_language_subtitle': 'Choose your preferred language',
    'khmer_title': 'ភាសាខ្មែរ',
    'khmer_subtitle': 'Khmer',
    'english_title': 'English',
    'english_subtitle': 'English',
    'clear_cache_confirm_subtitle': 'Are you sure you want to clear temporary cache?',
    'current_cache_size': 'Current Cache Size',
    'temporary_data_size': 'Temporary Data Size',
    'clear_cache_notice': 'Clearing cache will not affect your account or personal data. It helps keep the app running smoothly.',
    'clear_now': 'Clear Now',
    'cache_cleared': 'Temporary cache cleared',
    'contact_us_title': 'Contact Us',
    'direct_call': 'Direct Call',
    'call_now': 'Call Now',
    'send_message': 'Message',
    'chat': 'Chat',
    'fast_reply_24_7': 'Fast reply 24/7',
    'daily_hours': 'Daily: 8:00 AM - 9:00 PM',
    'additional_info': 'Additional Information',
    'working_hours': 'Working Hours',
    'head_office': 'Head Office',
    'cannot_open_link': 'Unable to open this app or link on your device',
    'terms_policy_title': 'Terms & Policy',
    'service_agreement': 'Service Agreement',
    'official_validity': 'Official Policy',
    'policy_section_1_title': 'Acceptance of Terms',
    'policy_section_1_body': 'By accessing and registering an account in this app, you agree to comply with all applicable terms and conditions. If you do not agree, please discontinue using the service.',
    'policy_section_2_title': 'Account & Security',
    'policy_section_2_body': 'Users are fully responsible for maintaining the confidentiality of their password and all activities under their account. Please notify us immediately of any unauthorized access.',
    'policy_section_3_title': 'Personal Data Protection',
    'policy_section_3_body': 'Customer personal information is protected with strong security measures in accordance with personal data protection standards and is never shared with third parties without permission.',
    'policy_section_4_title': 'User Obligations',
    'policy_section_4_item_1': 'Provide accurate and truthful identity information.',
    'policy_section_4_item_2': 'Do not use the service for fraudulent or unlawful purposes.',
    'policy_section_4_item_3': 'Respect intellectual property and trademarks of the app.',
    'policy_section_5_title': 'Changes & Amendments',
    'policy_section_5_body': 'We reserve the right to modify these terms at any time. Any updates will be announced publicly in the app before taking official effect.',
    'policy_help_prompt': 'If you have questions about these terms, please contact 24/7 support via:',
    'help_center': 'Help Center',
    'accept_and_agree': 'I have read and agree',
    'logout_confirm_title': 'Logout?',
    'logout_confirm_message': 'Are you sure you want to log out of your account?',
    'delete_account_confirm_title': 'Delete Account?',
    'delete_account_confirm_message': 'Deleting your account is permanent and removes all associated data, booking history, and preferences. This action cannot be undone.',
    'type_delete_prompt': 'Please type "delete" to confirm',
    'delete_keyword': 'delete',
    'delete': 'Delete',
    'load_profile_error': 'Unable to load your profile. Please try again.',
    'retry': 'Retry',
    'photo_picker_unavailable': 'Photo picker is not available yet.',
    'edit_profile_info_hint': 'Update your personal details and contact information.',
    'generic_error': 'Something went wrong. Please try again.',
  };

  static const Map<String, String> _km = {
    'cancel': 'បោះបង់',
    'confirm': 'យល់ព្រម',
    'profile_greeting': 'សួស្តី',
    'profile_subtitle': 'គ្រប់គ្រង និងកំណត់ព័ត៌មានគណនីរបស់អ្នក',
    'edit_profile': 'កែប្រែព័ត៌មាន',
    'edit_profile_subtitle': 'កែប្រែឈ្មោះ លេខទូរស័ព្ទ និងរូបភាព',
    'settings': 'ការកំណត់',
    'language': 'ភាសា',
    'language_badge': 'ភាសាខ្មែរ (KH)',
    'contact_us': 'ទំនាក់ទំនងពួកយើង',
    'terms_policy': 'លក្ខខណ្ឌ និងគោលការណ៍',
    'clear_cache': 'សំអាត Cache',
    'delete_account': 'លុបគណនី',
    'logout': 'ចាកចេញ',
    'app_version': 'កំណែកម្មវិធី',
    'tap_to_change_photo': 'ចុចដើម្បីប្តូររូបភាពគណនី',
    'choose_photo_source': 'ជ្រើសរើសប្រភពរូបភាព',
    'camera': 'កាមេរ៉ា',
    'gallery': 'វិចិត្រសាល',
    'last_name': 'នាមត្រកូល',
    'first_name': 'នាមខ្លួន',
    'gender': 'ភេទ (Gender)',
    'gender_male': 'ប្រុស',
    'gender_female': 'ស្រី',
    'gender_other': 'ផ្សេងទៀត',
    'date_of_birth': 'ថ្ងៃខែឆ្នាំកំណើត',
    'select_birth_date': 'ជ្រើសរើសថ្ងៃខែឆ្នាំកំណើត',
    'nationality': 'សញ្ជាតិ',
    'nationality_hint': 'បញ្ចូលសញ្ជាតិ',
    'phone_number': 'លេខទូរស័ព្ទ',
    'email': 'អ៊ីមែល (Email)',
    'email_social_locked': 'គ្រប់គ្រងដោយគណនីសង្គម',
    'password': 'ពាក្យសម្ងាត់',
    'change_password': 'ប្តូរពាក្យសម្ងាត់',
    'save_changes': 'រក្សាទុកការផ្លាស់ប្តូរ',
    'profile_updated': 'បានរក្សាទុកព័ត៌មានដោយជោគជ័យ',
    'discard_changes_title': 'បោះបង់ការផ្លាស់ប្តូរ?',
    'discard_changes_message': 'អ្នកមានការផ្លាស់ប្តូរដែលមិនទាន់រក្សាទុក។ តើអ្នកប្រាកដជាចង់ចាកចេញមែនទេ?',
    'discard': 'បោះបង់',
    'keep_editing': 'បន្តកែប្រែ',
    'field_required': 'សូមបំពេញព័ត៌មាននេះ',
    'invalid_email': 'សូមបញ្ចូលអ៊ីមែលឱ្យបានត្រឹមត្រូវ',
    'invalid_phone': 'សូមបញ្ចូលលេខទូរស័ព្ទឱ្យបានត្រឹមត្រូវ',
    'change_password_title': 'ប្តូរពាក្យសម្ងាត់',
    'change_password_subtitle': 'សូមបញ្ចូលពាក្យសម្ងាត់បច្ចុប្បន្ន និងបង្កើតពាក្យសម្ងាត់ថ្មី។',
    'current_password': 'ពាក្យសម្ងាត់បច្ចុប្បន្ន',
    'new_password': 'ពាក្យសម្ងាត់ថ្មី',
    'confirm_new_password': 'បញ្ជាក់ពាក្យសម្ងាត់ថ្មី',
    'update_password': 'ធ្វើបច្ចុប្បន្នភាពពាក្យសម្ងាត់',
    'password_updated': 'បានប្តូរពាក្យសម្ងាត់ដោយជោគជ័យ',
    'password_min_length': 'ពាក្យសម្ងាត់ត្រូវមានយ៉ាងតិច ៨ តួអក្សរ',
    'password_mismatch': 'ពាក្យសម្ងាត់ថ្មីមិនដូចគ្នាទេ',
    'password_same_as_current': 'ពាក្យសម្ងាត់ថ្មីត្រូវតែខុសពីពាក្យសម្ងាត់បច្ចុប្បន្ន',
    'change_language': 'ប្តូរភាសា',
    'change_language_subtitle': 'ជ្រើសរើសភាសាដែលអ្នកពេញចិត្ត',
    'khmer_title': 'ភាសាខ្មែរ',
    'khmer_subtitle': 'Khmer',
    'english_title': 'English',
    'english_subtitle': 'English',
    'clear_cache_confirm_subtitle': 'តើអ្នកប្រាកដទេថាចង់សំអាតទិន្នន័យបណ្តោះអាសន្ន?',
    'current_cache_size': 'ទំហំ Cache បច្ចុប្បន្ន',
    'temporary_data_size': 'ទំហំទិន្នន័យបណ្តោះអាសន្ន',
    'clear_cache_notice': 'ការសំអាត Cache នឹងមិនប៉ះពាល់ដល់គណនី ឬទិន្នន័យផ្ទាល់ខ្លួនរបស់អ្នកឡើយ។ វានឹងជួយឱ្យកម្មវិធីដំណើរការលឿនជាងមុន។',
    'clear_now': 'សំអាតឥឡូវនេះ',
    'cache_cleared': 'បានសំអាត Cache រួចរាល់',
    'contact_us_title': 'ទំនាក់ទំនងពួកយើង',
    'direct_call': 'ទូរស័ព្ទហៅផ្ទាល់',
    'call_now': 'ហៅចេញ',
    'send_message': 'ផ្ញើសារ',
    'chat': 'ឆាត',
    'fast_reply_24_7': 'ឆ្លើយតបរហ័ស ២៤/៧',
    'daily_hours': 'រៀងរាល់ថ្ងៃ: 8:00 ព្រឹក - 9:00 យប់',
    'additional_info': 'ព័ត៌មានបន្ថែម',
    'working_hours': 'ម៉ោងធ្វើការ',
    'head_office': 'ការិយាល័យកណ្តាល',
    'cannot_open_link': 'មិនអាចបើកតំណភ្ជាប់នេះនៅលើឧបករណ៍របស់អ្នកបានទេ',
    'terms_policy_title': 'លក្ខខណ្ឌ និងគោលការណ៍',
    'service_agreement': 'កិច្ចព្រមព្រៀងសេវាកម្ម',
    'official_validity': 'សុពលភាពផ្លូវការ',
    'policy_section_1_title': 'ការទទួលស្គាល់លក្ខខណ្ឌ',
    'policy_section_1_body': 'តាមរយៈការចូលប្រើប្រាស់ និងចុះឈ្មោះគណនីក្នុងកម្មវិធីនេះ អ្នកយល់ព្រមគោរពតាមលក្ខខណ្ឌ និងបទប្បញ្ញត្តិទាំងអស់ដែលបានកំណត់។ ប្រសិនបើលោកអ្នកមិនយល់ព្រម សូមមេត្តាផ្អាកការប្រើប្រាស់សេវាកម្មនេះ។',
    'policy_section_2_title': 'គណនី និងសុវត្ថិភាព',
    'policy_section_2_body': 'អ្នកប្រើប្រាស់ត្រូវទទួលខុសត្រូវទាំងស្រុងលើការរក្សាសម្ងាត់នៃលេខកូដសម្ងាត់ (Password) និងរាល់សកម្មភាពទាំងអស់ដែលកើតឡើងក្រោមគណនីរបស់អ្នក។ សូមជូនដំណឹងមកយើងខ្ញុំជាបន្ទាន់ប្រសិនបើមានការចូលប្រើប្រាស់ដោយគ្មានការអនុញ្ញាត។',
    'policy_section_3_title': 'ការការពារទិន្នន័យផ្ទាល់ខ្លួន',
    'policy_section_3_body': 'រាល់ទិន្នន័យឯកជនរបស់អតិថិជនត្រូវបានរក្សាទុកដោយប្រព័ន្ធសុវត្ថិភាពខ្ពស់ ស្របតាមច្បាប់ស្តីពីការការពារទិន្នន័យបុគ្គល និងមិនត្រូវបានចែករំលែកទៅភាគីទីបីដោយគ្មានការអនុញ្ញាតឡើយ។',
    'policy_section_4_title': 'កាតព្វកិច្ចរបស់អ្នកប្រើប្រាស់',
    'policy_section_4_item_1': 'ផ្តល់ព័ត៌មានអត្តសញ្ញាណដែលពិតប្រាកដ និងត្រឹមត្រូវ។',
    'policy_section_4_item_2': 'មិនប្រើប្រាស់សេវាកម្មក្នុងគោលបំណងក្លែងបន្លំ ឬខុសច្បាប់។',
    'policy_section_4_item_3': 'គោរពកម្មសិទ្ធិបញ្ញា និងពាណិជ្ជសញ្ញានៃកម្មវិធី។',
    'policy_section_5_title': 'ការផ្លាស់ប្តូរ និងការកែប្រែ',
    'policy_section_5_body': 'យើងខ្ញុំសូមរក្សាសិទ្ធិក្នុងការកែប្រែលក្ខខណ្ឌទាំងនេះនៅពេលណាមួយ។ រាល់ការផ្លាស់ប្តូរនឹងត្រូវជូនដំណឹងជាសាធារណៈនៅក្នុងកម្មវិធីមុនពេលអនុវត្តជាផ្លូវការ។',
    'policy_help_prompt': 'ប្រសិនបើលោកអ្នកមានចម្ងល់បន្ថែមអំពីលក្ខខណ្ឌសេវាកម្ម សូមទាក់ទងផ្នែកបម្រើអតិថិជន ២៤/៧ តាមរយៈ៖',
    'help_center': 'មជ្ឈមណ្ឌលជំនួយ',
    'accept_and_agree': 'ខ្ញុំបានអាន និងយល់ព្រម',
    'logout_confirm_title': 'ចង់ចាកចេញ?',
    'logout_confirm_message': 'តើអ្នកចង់ចាកចេញពីគណនីមែនទេ?',
    'delete_account_confirm_title': 'តើអ្នកចង់លុបគណនី?',
    'delete_account_confirm_message': 'ការលុបគណនីរបស់អ្នកជាអចិន្ត្រៃយ៍ និងទិន្នន័យទាំងអស់ដែលពាក់ព័ន្ធ រួមមានប្រវត្តិការប្រើប្រាស់ និងការកំណត់ផ្សេងៗរបស់អ្នក។ សកម្មភាពនេះមិនអាចត្រឡប់វិញបានទេ។',
    'type_delete_prompt': 'សូមសរសេរ “delete” ដើម្បីលុប',
    'delete_keyword': 'delete',
    'delete': 'លុប',
    'load_profile_error': 'មិនអាចផ្ទុកព័ត៌មានគណនីបានទេ។ សូមព្យាយាមម្តងទៀត។',
    'retry': 'ព្យាយាមម្តងទៀត',
    'photo_picker_unavailable': 'មុខងារជ្រើសរើសរូបភាពមិនទាន់អាចប្រើបានទេ។',
    'edit_profile_info_hint': 'កែប្រែព័ត៌មានផ្ទាល់ខ្លួន និងព័ត៌មានទំនាក់ទំនងរបស់អ្នក។',
    'generic_error': 'មានបញ្ហាកើតឡើង។ សូមព្យាយាមម្តងទៀត។',
  };
}

/// Manages the active locale for the Profile module.
class ProfileLocaleController extends ChangeNotifier {
  static const String _prefsKey = 'camride_profile_locale';

  Locale _locale;

  ProfileLocaleController({Locale initialLocale = const Locale('km')})
      : _locale = initialLocale;

  Locale get locale => _locale;
  String get languageCode => _locale.languageCode;
  ProfileLocalizations get strings => ProfileLocalizations(_locale);

  Future<void> loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefsKey);
      if ((saved == 'km' || saved == 'en') &&
          saved != _locale.languageCode) {
        _locale = Locale(saved!);
        notifyListeners();
      }
    } catch (_) {
      // Ignore storage errors in tests/environments without platform channels.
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
      // Ignore storage errors in tests/environments without platform channels.
    }
  }
}

/// Exposes [ProfileLocaleController] to Profile screens, sheets, and dialogs.
class ProfileLocaleScope extends InheritedNotifier<ProfileLocaleController> {
  const ProfileLocaleScope({
    super.key,
    required ProfileLocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static ProfileLocaleController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<ProfileLocaleScope>()
        ?.notifier;
  }

  static ProfileLocalizations stringsOf(BuildContext context) {
    final controller = maybeOf(context);
    return controller?.strings ?? const ProfileLocalizations(Locale('km'));
  }
}
