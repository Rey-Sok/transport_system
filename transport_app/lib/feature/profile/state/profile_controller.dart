import 'package:flutter/foundation.dart';

import '../data/models/passenger_profile.dart';
import '../data/models/support_info.dart';
import '../data/repositories/profile_repository.dart';
import '../data/services/profile_api_client.dart';
import '../data/services/profile_cache_helper.dart';

/// State controller for the Profile module.
class ProfileController extends ChangeNotifier {
  final ProfileRepository _repository;
  final ProfileCacheHelper _cacheHelper;

  PassengerProfile? _profile;
  SupportInfo _supportInfo = SupportInfo.placeholder();
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  int _cacheBytes = 0;
  final String appVersion;

  ProfileController({
    required this._repository,
    ProfileCacheHelper? cacheHelper,
    this.appVersion = '1.0.0 (Build 1)',
  }) : _cacheHelper = cacheHelper ?? const ProfileCacheHelper();

  PassengerProfile? get profile => _profile;
  SupportInfo get supportInfo => _supportInfo;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  int get cacheBytes => _cacheBytes;
  String get formattedCacheSize => ProfileCacheHelper.formatBytes(_cacheBytes);

  Future<void> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait<dynamic>([
        _repository.fetchProfile(),
        _cacheHelper.getCacheSizeBytes(),
        _repository.fetchSupportInfo(),
      ]);
      _profile = results[0] as PassengerProfile;
      _cacheBytes = results[1] as int;
      _supportInfo = results[2] as SupportInfo;
    } on ProfileApiException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile(
    PassengerProfile updated, {
    String? newAvatarLocalPath,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      var payload = updated;
      if (newAvatarLocalPath != null && newAvatarLocalPath.isNotEmpty) {
        final uploadedUrl = await _repository.uploadAvatar(newAvatarLocalPath);
        payload = updated.copyWith(profileImage: uploadedUrl);
      }

      _profile = await _repository.updateProfile(payload);
      return true;
    } on ProfileApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return true;
    } on ProfileApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> clearCache() async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _cacheHelper.clearCache();
      _cacheBytes = await _cacheHelper.getCacheSizeBytes();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> logout() async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.logout();
      _profile = null;
      return true;
    } on ProfileApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> deleteAccount({required String confirmation}) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteAccount(confirmation: confirmation);
      _profile = null;
      return true;
    } on ProfileApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }
}
