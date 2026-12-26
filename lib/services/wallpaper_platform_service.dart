import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/wallpaper_item.dart';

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

/// Bridges wallpaper apply & gallery save actions to native Android
/// WallpaperManager and MediaStore while offering graceful fallbacks on
/// iOS (where OS sandboxing prevents third-party wallpaper changes) and Web.
class WallpaperPlatformService {
  WallpaperPlatformService._();

  static const MethodChannel _channel = MethodChannel('com.prismwall/wallpaper');

  static Future<WallpaperPlatformResult> applyWallpaper({
    required WallpaperItem item,
    required WallpaperTarget target,
    Uint8List? renderedBytes,
    Uint8List? pairedHomeBytes,
  }) async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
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

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      return WallpaperPlatformResult(
        appliedNatively: false,
        message: 'Saved "${item.title}" — set it from iOS Photos → Use as Wallpaper.',
      );
    }

    return WallpaperPlatformResult(
      appliedNatively: false,
      message: 'Set "${item.title}" as active ${target.label} preview',
    );
  }

  static Future<WallpaperPlatformResult> saveWallpaper({
    required WallpaperItem item,
    Uint8List? renderedBytes,
  }) async {
    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        renderedBytes != null &&
        renderedBytes.isNotEmpty) {
      try {
        final ext = item.assetPath?.endsWith('.jpg') == true ? 'jpg' : 'png';
        final safeName = item.title
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
            .replaceAll(RegExp(r'^_+|_+$'), '');
        final ok = await _channel.invokeMethod<bool>('saveToGallery', {
          'bytes': renderedBytes,
          'fileName': '${safeName.isEmpty ? item.id : safeName}.$ext',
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
          message: 'Save failed: ${e.message ?? e.code}',
        );
      } on MissingPluginException {
        // Fallback below
      }
    }

    return WallpaperPlatformResult(
      appliedNatively: false,
      message: 'Saved "${item.title}" (${item.resolution}) to your Saved collection',
    );
  }
}
