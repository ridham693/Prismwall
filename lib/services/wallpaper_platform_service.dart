import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/wallpaper_item.dart';
import 'web_download_stub.dart'
    if (dart.library.js_interop) 'web_download_web.dart';

enum WallpaperTarget {
  home,
  lock,
  both,
}

extension WallpaperTargetX on WallpaperTarget {
  String get label => switch (this) {
        WallpaperTarget.home => 'Home Screen',
        WallpaperTarget.lock => 'Lock Screen',
        WallpaperTarget.both => 'Home & Lock',
      };
}

class WallpaperPlatformResult {
  const WallpaperPlatformResult({
    required this.appliedNatively,
    required this.message,
  });

  final bool appliedNatively;
  final String message;
}

/// Bridges wallpaper apply, gallery save, share, private photo storage, and
/// Android JobScheduler auto-rotation while offering real browser downloads on
/// Web and honest OS-sandbox guidance on iOS.
class WallpaperPlatformService {
  WallpaperPlatformService._();

  static const MethodChannel _channel = MethodChannel('com.prismwall/wallpaper');

  static bool get isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static bool get isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static String _safeFileName(WallpaperItem item, {String? fallbackExt}) {
    final ext = fallbackExt ?? (item.assetPath?.endsWith('.jpg') == true ? 'jpg' : 'png');
    final safeName = item.title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return '${safeName.isEmpty ? item.id : safeName}.$ext';
  }

  static Future<WallpaperPlatformResult> applyWallpaper({
    required WallpaperItem item,
    required WallpaperTarget target,
    Uint8List? renderedBytes,
    Uint8List? pairedHomeBytes,
  }) async {
    if (isAndroid) {
      try {
        final ok = await _channel.invokeMethod<bool>('setWallpaper', {
          'bytes': renderedBytes,
          'homeBytes': pairedHomeBytes,
          'assetPath': item.assetPath,
          'target': target.name,
        });
        if (ok == true) {
          final pairSuffix = (target == WallpaperTarget.both && pairedHomeBytes != null)
              ? ' (sharp lock + blurred home pair)'
              : '';
          return WallpaperPlatformResult(
            appliedNatively: true,
            message: 'Applied "${item.title}" to ${target.label}$pairSuffix',
          );
        }
      } on MissingPluginException {
        return const WallpaperPlatformResult(
          appliedNatively: false,
          message: 'Rebuild the Android app to enable native WallpaperManager.',
        );
      } on PlatformException catch (e) {
        return WallpaperPlatformResult(
          appliedNatively: false,
          message: 'Could not apply wallpaper: ${e.message ?? e.code}',
        );
      }
    }

    if (isIOS) {
      return WallpaperPlatformResult(
        appliedNatively: false,
        message: 'iOS does not allow third-party apps to change wallpapers directly — tap Save, then set it in Photos.',
      );
    }

    return WallpaperPlatformResult(
      appliedNatively: false,
      message: 'Previewing "${item.title}" as active ${target.label} (apply natively in the Android app).',
    );
  }

  static Future<WallpaperPlatformResult> saveWallpaper({
    required WallpaperItem item,
    Uint8List? renderedBytes,
  }) async {
    final fileName = _safeFileName(item, fallbackExt: renderedBytes != null ? 'png' : null);

    if (isAndroid && renderedBytes != null && renderedBytes.isNotEmpty) {
      try {
        final ok = await _channel.invokeMethod<bool>('saveToGallery', {
          'bytes': renderedBytes,
          'fileName': fileName,
        });
        if (ok == true) {
          return WallpaperPlatformResult(
            appliedNatively: true,
            message: 'Saved "${item.title}" to Pictures/PrismWall',
          );
        }
      } on PlatformException catch (e) {
        return WallpaperPlatformResult(
          appliedNatively: false,
          message: e.code == 'PERMISSION_DENIED'
              ? 'Storage permission denied — allow storage access to save wallpapers.'
              : 'Save failed: ${e.message ?? e.code}',
        );
      } on MissingPluginException {
        // Fallback below
      }
    }

    if (kIsWeb && renderedBytes != null && renderedBytes.isNotEmpty) {
      final mime = fileName.endsWith('.jpg') ? 'image/jpeg' : 'image/png';
      final ok = downloadBytesOnWeb(renderedBytes, fileName, mime);
      if (ok) {
        return WallpaperPlatformResult(
          appliedNatively: true,
          message: 'Downloaded "$fileName"',
        );
      }
    }

    if (isIOS) {
      return WallpaperPlatformResult(
        appliedNatively: false,
        message: 'Added "${item.title}" to Downloaded (tap Share to save in Photos on iOS).',
      );
    }

    return WallpaperPlatformResult(
      appliedNatively: false,
      message: 'Added "${item.title}" (${item.resolution}) to Downloaded',
    );
  }

  static Future<WallpaperPlatformResult> shareWallpaper({
    required WallpaperItem item,
    required Uint8List? renderedBytes,
  }) async {
    if (renderedBytes == null || renderedBytes.isEmpty) {
      return const WallpaperPlatformResult(
        appliedNatively: false,
        message: 'Could not render image for sharing.',
      );
    }
    final fileName = _safeFileName(item, fallbackExt: 'png');

    if (isAndroid) {
      try {
        final ok = await _channel.invokeMethod<bool>('shareImage', {
          'bytes': renderedBytes,
          'fileName': fileName,
          'title': item.title,
        });
        if (ok == true) {
          return const WallpaperPlatformResult(
            appliedNatively: true,
            message: 'Opening share sheet...',
          );
        }
      } on PlatformException catch (e) {
        return WallpaperPlatformResult(
          appliedNatively: false,
          message: 'Share failed: ${e.message ?? e.code}',
        );
      } on MissingPluginException {
        // Fallback below
      }
    }

    if (kIsWeb) {
      final ok = downloadBytesOnWeb(renderedBytes, fileName, 'image/png');
      if (ok) {
        return WallpaperPlatformResult(
          appliedNatively: true,
          message: 'Downloaded "$fileName" for sharing',
        );
      }
    }

    return WallpaperPlatformResult(
      appliedNatively: false,
      message: 'Ready to share "${item.title}" — use the Android app for direct share sheet.',
    );
  }

  static Future<String?> saveCustomFile({
    required String fileName,
    required Uint8List bytes,
  }) async {
    if (!isAndroid) return null;
    try {
      return await _channel.invokeMethod<String>('saveCustomFile', {
        'fileName': fileName,
        'bytes': bytes,
      });
    } catch (_) {
      return null;
    }
  }

  static Future<Uint8List?> readCustomFile(String fileName) async {
    if (!isAndroid) return null;
    try {
      return await _channel.invokeMethod<Uint8List>('readCustomFile', {
        'fileName': fileName,
      });
    } catch (_) {
      return null;
    }
  }

  static Future<bool> deleteCustomFile(String fileName) async {
    if (!isAndroid) return false;
    try {
      return (await _channel.invokeMethod<bool>('deleteCustomFile', {
            'fileName': fileName,
          })) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<WallpaperPlatformResult> scheduleAutoRotate({
    required String frequency,
    required String target,
    required List<String> assetPaths,
    List<String> customFiles = const [],
  }) async {
    if (!isAndroid) {
      return const WallpaperPlatformResult(
        appliedNatively: false,
        message: 'Background auto-rotate is supported on Android only.',
      );
    }
    try {
      final ok = await _channel.invokeMethod<bool>('scheduleAutoRotate', {
        'frequency': frequency,
        'target': target,
        'assetPaths': assetPaths,
        'customFiles': customFiles,
      });
      if (frequency == 'off') {
        return const WallpaperPlatformResult(
          appliedNatively: true,
          message: 'Auto-rotate turned off',
        );
      }
      if (ok == true) {
        return WallpaperPlatformResult(
          appliedNatively: true,
          message: 'Scheduled $frequency auto-rotate via Android JobScheduler',
        );
      }
      return const WallpaperPlatformResult(
        appliedNatively: false,
        message: 'Select a pack with bundled images or saved photos to auto-rotate.',
      );
    } catch (e) {
      return WallpaperPlatformResult(
        appliedNatively: false,
        message: 'Auto-rotate scheduling failed: $e',
      );
    }
  }

  static Future<WallpaperPlatformResult> rotateNow() async {
    if (!isAndroid) {
      return const WallpaperPlatformResult(
        appliedNatively: false,
        message: 'Instant native rotation is available on Android.',
      );
    }
    try {
      final ok = await _channel.invokeMethod<bool>('rotateNow');
      if (ok == true) {
        return const WallpaperPlatformResult(
          appliedNatively: true,
          message: 'Rotated to next wallpaper in pack!',
        );
      }
      return const WallpaperPlatformResult(
        appliedNatively: false,
        message: 'Queue a pack with Auto-Rotate first before rotating.',
      );
    } catch (e) {
      return WallpaperPlatformResult(
        appliedNatively: false,
        message: 'Rotate failed: $e',
      );
    }
  }
}
