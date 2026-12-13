import 'dart:io';

import 'package:flutter/painting.dart';

/// Calculates and clears temporary cache files and Flutter's in-memory image cache.
///
/// Security guarantee: Never touches authentication tokens or session storage.
class ProfileCacheHelper {
  final Directory? _cacheDirectoryOverride;

  const ProfileCacheHelper({Directory? cacheDirectory})
      : _cacheDirectoryOverride = cacheDirectory;

  Future<Directory> _resolveCacheDirectory() async {
    if (_cacheDirectoryOverride != null) {
      return _cacheDirectoryOverride;
    }
    return Directory('${Directory.systemTemp.path}/camride_cache');
  }

  /// Returns total size in bytes of temporary cache files.
  Future<int> getCacheSizeBytes() async {
    final dir = await _resolveCacheDirectory();
    if (!await dir.exists()) return 0;

    var total = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }

  /// Clears temporary cache files and Flutter's in-memory image cache.
  /// Leaves auth tokens and user preferences untouched.
  Future<void> clearCache() async {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();

    final dir = await _resolveCacheDirectory();
    if (!await dir.exists()) return;

    await for (final entity in dir.list(followLinks: false)) {
      await entity.delete(recursive: true);
    }
  }

  /// Formats [bytes] into a human-readable string (e.g., `0.0 MB`, `256 KB`, `12.4 MB`).
  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0.0 MB';
    if (bytes < 1024 * 1024) {
      final kb = bytes / 1024;
      return '${kb.toStringAsFixed(1)} KB';
    }
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }
}
