import 'package:flutter/foundation.dart';

import '../data/models/passenger_profile.dart';
import '../data/models/support_info.dart';
import '../data/repositories/profile_repository.dart';
import '../data/services/profile_api_client.dart';
import '../data/services/profile_cache_helper.dart';
import '../data/services/profile_local_avatar_storage.dart';

/// State controller for the Profile module.
class ProfileController extends ChangeNotifier {
  static final ChangeNotifier profileUpdates = ChangeNotifier();
  static PassengerProfile? latestProfile;

  static void notifyProfileUpdated([PassengerProfile? profile]) {
    if (profile != null) {
      latestProfile = profile;
    }
    profileUpdates.notifyListeners();
  }

  final ProfileRepository _repository;
  final ProfileCacheHelper _cacheHelper;
  final ProfileLocalAvatarStorage? _localAvatarStorage;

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
    this._localAvatarStorage,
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
      var loadedProfile = results[0] as PassengerProfile;
      if ((loadedProfile.profileImage == null ||
              loadedProfile.profileImage!.isEmpty) &&
          _localAvatarStorage != null) {
        final localAvatar = await _localAvatarStorage.getSavedAvatarPath(
          loadedProfile.passengerId,
        );
        if (localAvatar != null && localAvatar.isNotEmpty) {
          loadedProfile = loadedProfile.copyWith(profileImage: localAvatar);
        }
      }
      _profile = loadedProfile;
      latestProfile = loadedProfile;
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
      String? localSavedAvatarPath;
      if (newAvatarLocalPath != null && newAvatarLocalPath.isNotEmpty) {
        try {
          final uploadedUrl = await _repository.uploadAvatar(newAvatarLocalPath);
          payload = updated.copyWith(profileImage: uploadedUrl);
        } on ProfileApiException catch (e) {
          if (e.statusCode == 501 && _localAvatarStorage != null) {
            localSavedAvatarPath = await _localAvatarStorage.saveAvatarFile(
              updated.passengerId,
              newAvatarLocalPath,
            );
          } else {
            rethrow;
          }
        }
      }

      var savedProfile = await _repository.updateProfile(payload);
      if (localSavedAvatarPath != null) {
        savedProfile = savedProfile.copyWith(profileImage: localSavedAvatarPath);
      } else if ((savedProfile.profileImage == null ||
              savedProfile.profileImage!.isEmpty) &&
          _localAvatarStorage != null) {
        final existingLocal = await _localAvatarStorage.getSavedAvatarPath(
          savedProfile.passengerId,
        );
        if (existingLocal != null && existingLocal.isNotEmpty) {
          savedProfile = savedProfile.copyWith(profileImage: existingLocal);
        }
      }
      _profile = savedProfile;
      latestProfile = savedProfile;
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
      latestProfile = null;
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
      latestProfile = null;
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
