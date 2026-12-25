import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists a locally chosen avatar image on the device when the backend
/// does not yet provide a file-upload endpoint.
abstract class ProfileLocalAvatarStorage {
  Future<String?> getSavedAvatarPath(int passengerId);
  Future<String> saveAvatarFile(int passengerId, String sourceFilePath);
  Future<void> clearAvatar(int passengerId);
}

/// Production implementation storing the copied image file in the app's
/// documents directory and its path in [SharedPreferences].
class LocalProfileAvatarStorage implements ProfileLocalAvatarStorage {
  static const String _keyPrefix = 'camride_local_avatar_';

  final Future<Directory> Function()? _directoryProvider;

  const LocalProfileAvatarStorage({
    this._directoryProvider,
  });

  String _prefsKey(int passengerId) => '$_keyPrefix$passengerId';

  @override
  Future<String?> getSavedAvatarPath(int passengerId) async {
    final prefs = await SharedPreferences.getInstance();
    final savedPath = prefs.getString(_prefsKey(passengerId));
    if (savedPath == null || savedPath.isEmpty) return null;

    if (!await File(savedPath).exists()) {
      await prefs.remove(_prefsKey(passengerId));
      return null;
    }
    return savedPath;
  }

  @override
  Future<String> saveAvatarFile(int passengerId, String sourceFilePath) async {
    final source = File(sourceFilePath);
    if (!await source.exists()) {
      throw FileSystemException('Selected image file not found', sourceFilePath);
    }

    final prefs = await SharedPreferences.getInstance();
    final previousPath = prefs.getString(_prefsKey(passengerId));

    final dir = await (_directoryProvider?.call() ??
        getApplicationDocumentsDirectory());
    final ext = _extractExtension(sourceFilePath);
    final ts = DateTime.now().millisecondsSinceEpoch;
    final targetPath = '${dir.path}/camride_avatar_${passengerId}_$ts$ext';
    final copied = await source.copy(targetPath);

    if (previousPath != null &&
        previousPath.isNotEmpty &&
        previousPath != copied.path) {
      final previousFile = File(previousPath);
      if (await previousFile.exists()) {
        await previousFile.delete();
      }
    }

    await prefs.setString(_prefsKey(passengerId), copied.path);
    return copied.path;
  }

  @override
  Future<void> clearAvatar(int passengerId) async {
    final prefs = await SharedPreferences.getInstance();
    final savedPath = prefs.getString(_prefsKey(passengerId));
    if (savedPath != null && savedPath.isNotEmpty) {
      final file = File(savedPath);
      if (await file.exists()) {
        await file.delete();
      }
    }
    await prefs.remove(_prefsKey(passengerId));
  }

  String _extractExtension(String path) {
    final dotIndex = path.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex < path.lastIndexOf('/')) {
      return '.jpg';
    }
    final ext = path.substring(dotIndex);
    return ext.length <= 6 ? ext : '.jpg';
  }
}

/// In-memory avatar storage for unit/widget tests.
class InMemoryProfileLocalAvatarStorage implements ProfileLocalAvatarStorage {
  final Map<int, String> _paths = {};

  @override
  Future<String?> getSavedAvatarPath(int passengerId) async =>
      _paths[passengerId];

  @override
  Future<String> saveAvatarFile(int passengerId, String sourceFilePath) async {
    _paths[passengerId] = sourceFilePath;
    return sourceFilePath;
  }

  @override
  Future<void> clearAvatar(int passengerId) async {
    _paths.remove(passengerId);
  }
}
