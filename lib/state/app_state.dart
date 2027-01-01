import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/wallpaper_catalog.dart';
import '../models/wallpaper_item.dart';
import '../services/wallpaper_platform_service.dart';
import '../theme/app_design_theme.dart';

enum RotationFrequency {
  off,
  hourly,
  daily,
}

extension RotationFrequencyX on RotationFrequency {
  String get label => switch (this) {
        RotationFrequency.off => 'Off',
        RotationFrequency.hourly => 'Every Hour',
        RotationFrequency.daily => 'Daily',
      };
}

class AppState extends ChangeNotifier {
  AppState({bool initialOnboardingDone = false})
      : _onboardingCompleted = initialOnboardingDone;

  static const _prefsKey = 'prismwall_state_v2';

  SharedPreferences? _prefs;
  bool _hydrated = false;
  bool _onboardingCompleted;

  AppDesignId _designId = AppDesignId.obsidian;
  CornerStyle _cornerStyle = CornerStyle.balanced;
  GridDensity _gridDensity = GridDensity.gallery;
  ClockStyle _clockStyle = ClockStyle.minimal;
  ClockFontFamily _clockFont = ClockFontFamily.clean;
  ClockTimeMode _clockTimeMode = ClockTimeMode.live;
  TimeOfDay _customClockTime = const TimeOfDay(hour: 9, minute: 41);
  bool _use24HourClock = false;
  bool _showClockSeconds = false;
  double _clockScale = 1.0;
  double _clockOpacity = 1.0;
  ClockAlign _clockAlign = ClockAlign.center;
  ClockDateFormat _clockDateFormat = ClockDateFormat.full;
  String _customClockBanner = '';
  ClockEffect _clockEffect = ClockEffect.shadow;
  bool _parallaxEnabled = true;
  LockWidgetRow _lockWidgetRow = LockWidgetRow.iosClassic;
  NotchPreviewStyle _notchStyle = NotchPreviewStyle.dynamicIsland;
  Color? _clockTint; // null = adaptive auto ink
  bool _pairBlurHome = true;

  WallpaperCategory _selectedCategory = WallpaperCategory.all;
  ColorTone? _selectedTone;
  String _searchQuery = '';
  int _visibleLimit = 48;

  final Set<String> _favoriteIds = {'min_arch', 'anime_torii', 'amoled_prism'};
  final Set<String> _savedSetIds = {'set_quiet_arch'};
  final List<String> _recentIds = [];
  final List<String> _downloadedIds = [];
  final List<WallpaperItem> _customWallpapers = [];
  final List<UserCollection> _collections = [];

  RotationFrequency _rotationFrequency = RotationFrequency.off;
  WallpaperTarget _rotationTarget = WallpaperTarget.both;
  String _rotationSetId = 'set_quiet_arch';
  String? _activeWallpaperId = 'min_arch';

  // Memoized caches
  List<WallpaperItem>? _cachedAllWallpapers;
  List<WallpaperItem>? _cachedFiltered;
  List<WallpaperItem>? _cachedFeatured;
  List<WallpaperItem>? _cachedRecommended;
  WallpaperItem? _cachedDaily;
  String? _cachedDailyKey;

  void _invalidateAllCache() {
    _cachedAllWallpapers = null;
    _cachedFiltered = null;
    _cachedRecommended = null;
  }

  void _invalidateFilterCache() {
    _cachedFiltered = null;
  }

  void _invalidateRecCache() {
    _cachedRecommended = null;
  }

  bool get isHydrated => _hydrated;
  bool get onboardingCompleted => _onboardingCompleted;

  AppDesignTheme get designTheme => AppDesignTheme.byId(_designId);
  AppDesignId get designId => _designId;
  CornerStyle get cornerStyle => _cornerStyle;
  GridDensity get gridDensity => _gridDensity;
  ClockStyle get clockStyle => _clockStyle;
  ClockFontFamily get clockFont => _clockFont;
  ClockTimeMode get clockTimeMode => _clockTimeMode;
  TimeOfDay get customClockTime => _customClockTime;
  bool get use24HourClock => _use24HourClock;
  bool get showClockSeconds => _showClockSeconds;
  double get clockScale => _clockScale;
  double get clockOpacity => _clockOpacity;
  ClockAlign get clockAlign => _clockAlign;
  ClockDateFormat get clockDateFormat => _clockDateFormat;
  String get customClockBanner => _customClockBanner;
  ClockEffect get clockEffect => _clockEffect;
  bool get parallaxEnabled => _parallaxEnabled;
  LockWidgetRow get lockWidgetRow => _lockWidgetRow;
  NotchPreviewStyle get notchStyle => _notchStyle;
  Color? get clockTint => _clockTint;
  bool get pairBlurHome => _pairBlurHome;

  WallpaperCategory get selectedCategory => _selectedCategory;
  ColorTone? get selectedTone => _selectedTone;
  String get searchQuery => _searchQuery;
  int get visibleLimit => _visibleLimit;

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  Set<String> get savedSetIds => Set.unmodifiable(_savedSetIds);
  List<String> get recentIds => List.unmodifiable(_recentIds);
  List<String> get downloadedIds => List.unmodifiable(_downloadedIds);
  List<WallpaperItem> get customWallpapers => List.unmodifiable(_customWallpapers);
  List<UserCollection> get collections => List.unmodifiable(_collections);

  RotationFrequency get rotationFrequency => _rotationFrequency;
  WallpaperTarget get rotationTarget => _rotationTarget;
  String get rotationSetId => _rotationSetId;
  String? get activeWallpaperId => _activeWallpaperId;

  List<WallpaperItem> get allWallpapers => _cachedAllWallpapers ??= [
        ..._customWallpapers,
        ...WallpaperCatalog.wallpapers,
      ];

  List<WallpaperItem> get featuredWallpapers => _cachedFeatured ??=
      WallpaperCatalog.wallpapers.where((w) => w.isFeatured).toList(growable: false);

  WallpaperItem get dailyWallpaper {
    final now = DateTime.now();
    final key = '${now.year}-${now.month}-${now.day}';
    if (_cachedDaily != null && _cachedDailyKey == key) return _cachedDaily!;
    final pool = WallpaperCatalog.featuredArtworks;
    final daySeed = now.year * 372 + now.month * 31 + now.day;
    final pick = pool[daySeed % pool.length];
    _cachedDaily = pick;
    _cachedDailyKey = key;
    return pick;
  }

  /// On-device color-harmony & mood recommender derived from favorites/recents.
  List<WallpaperItem> get recommendedWallpapers {
    if (_cachedRecommended != null) return _cachedRecommended!;
    final seedIds = <String>{..._favoriteIds, ..._recentIds.take(5)};
    if (seedIds.isEmpty) {
      return _cachedRecommended = featuredWallpapers.take(8).toList(growable: false);
    }

    final catWeights = <WallpaperCategory, double>{};
    final toneWeights = <ColorTone, double>{};
    double rSum = 0, gSum = 0, bSum = 0;
    int colorCount = 0;

    for (final id in seedIds) {
      final item = WallpaperCatalog.byId(id, _customWallpapers);
      if (item == null) continue;
      catWeights[item.category] = (catWeights[item.category] ?? 0) + 1.5;
      for (final t in item.tones) {
        toneWeights[t] = (toneWeights[t] ?? 0) + 1.0;
      }
      if (item.palette.isNotEmpty) {
        final primary = item.palette.first;
        rSum += primary.r;
        gSum += primary.g;
        bSum += primary.b;
        colorCount++;
      }
    }

    final avgR = colorCount > 0 ? rSum / colorCount : 0.2;
    final avgG = colorCount > 0 ? gSum / colorCount : 0.25;
    final avgB = colorCount > 0 ? bSum / colorCount : 0.3;

    // Score a diverse sample (all featured + spaced slice of the full catalog)
    final candidates = <WallpaperItem>[];
    for (var i = 0; i < WallpaperCatalog.wallpapers.length; i++) {
      final w = WallpaperCatalog.wallpapers[i];
      if (_favoriteIds.contains(w.id)) continue;
      if (w.isFeatured || i % 11 == 0) {
        candidates.add(w);
      }
    }

    final scored = candidates.map((w) {
      var score = catWeights[w.category] ?? 0.0;
      for (final t in w.tones) {
        score += toneWeights[t] ?? 0.0;
      }
      if (w.palette.isNotEmpty && colorCount > 0) {
        final c = w.palette.first;
        final dr = c.r - avgR;
        final dg = c.g - avgG;
        final db = c.b - avgB;
        final dist = math.sqrt(dr * dr + dg * dg + db * db);
        score += (1.73 - dist).clamp(0.0, 1.73) * 0.9;
      }
      if (w.is3D) score += 0.35;
      return (w, score);
    }).toList();

    scored.sort((a, b) => b.$2.compareTo(a.$2));
    return _cachedRecommended = scored.take(10).map((e) => e.$1).toList(growable: false);
  }

  List<WallpaperItem> get filteredWallpapers {
    if (_cachedFiltered != null) return _cachedFiltered!;
    final query = _searchQuery.trim().toLowerCase();
    final targetColor = _parseHexQuery(query);

    return _cachedFiltered = allWallpapers.where((w) {
      if (_selectedCategory != WallpaperCategory.all && w.category != _selectedCategory) {
        return false;
      }
      if (_selectedTone != null && !w.tones.contains(_selectedTone)) {
        return false;
      }
      if (query.isNotEmpty) {
        if (targetColor != null) {
          final hasCloseColor = w.palette.any((c) {
            final dr = c.r - targetColor.r;
            final dg = c.g - targetColor.g;
            final db = c.b - targetColor.b;
            return math.sqrt(dr * dr + dg * dg + db * db) < 0.42;
          });
          if (!hasCloseColor) return false;
        } else {
          final haystack =
              '${w.title} ${w.subtitle} ${w.category.label} ${w.artist} ${w.description} ${w.tones.map((t) => t.label).join(' ')}'
                  .toLowerCase();
          if (!haystack.contains(query)) return false;
        }
      }
      return true;
    }).toList(growable: false);
  }

  Color? _parseHexQuery(String raw) {
    final cleaned = raw.startsWith('#') ? raw.substring(1) : raw;
    if (!RegExp(r'^[0-9a-f]{6}$').hasMatch(cleaned)) return null;
    if (!raw.startsWith('#')) {
      // Only treat bare 6-char hex as color if it contains at least one digit
      if (!RegExp(r'\d').hasMatch(cleaned)) return null;
    }
    final value = int.tryParse('FF$cleaned', radix: 16);
    return value == null ? null : Color(value);
  }

  List<WallpaperItem> get favoriteWallpapers => allWallpapers
      .where((w) => _favoriteIds.contains(w.id))
      .toList(growable: false);

  List<WallpaperSet> get savedSets => WallpaperCatalog.sets
      .where((s) => _savedSetIds.contains(s.id))
      .toList(growable: false);

  List<WallpaperItem> get recentWallpapers => _recentIds
      .map((id) => WallpaperCatalog.byId(id, _customWallpapers))
      .whereType<WallpaperItem>()
      .toList(growable: false);

  List<WallpaperItem> get downloadedWallpapers => _downloadedIds
      .map((id) => WallpaperCatalog.byId(id, _customWallpapers))
      .whereType<WallpaperItem>()
      .toList(growable: false);

  List<WallpaperItem> collectionItems(UserCollection col) => col.wallpaperIds
      .map((id) => WallpaperCatalog.byId(id, _customWallpapers))
      .whereType<WallpaperItem>()
      .toList(growable: false);

  bool isFavorite(String id) => _favoriteIds.contains(id);
  bool isSetSaved(String id) => _savedSetIds.contains(id);
  bool isDownloaded(String id) => _downloadedIds.contains(id);

  Future<void> loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await loadFromPrefs(prefs);
    } catch (_) {
      _hydrated = true;
      notifyListeners();
    }
  }

  Future<void> loadFromPrefs(SharedPreferences prefs) async {
    _prefs = prefs;
    final raw = prefs.getString(_prefsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final json = jsonDecode(raw) as Map<String, dynamic>;
        _onboardingCompleted = (json['onboardingCompleted'] as bool?) ?? false;
        _designId = AppDesignId.values.firstWhere(
          (e) => e.name == json['designId'],
          orElse: () => AppDesignId.obsidian,
        );
        _cornerStyle = CornerStyle.values.firstWhere(
          (e) => e.name == json['cornerStyle'],
          orElse: () => CornerStyle.balanced,
        );
        _gridDensity = GridDensity.values.firstWhere(
          (e) => e.name == json['gridDensity'],
          orElse: () => GridDensity.gallery,
        );
        _clockStyle = ClockStyle.values.firstWhere(
          (e) => e.name == json['clockStyle'],
          orElse: () => ClockStyle.minimal,
        );
        _clockFont = ClockFontFamily.values.firstWhere(
          (e) => e.name == json['clockFont'],
          orElse: () => ClockFontFamily.clean,
        );
        _clockTimeMode = ClockTimeMode.values.firstWhere(
          (e) => e.name == json['clockTimeMode'],
          orElse: () => ClockTimeMode.live,
        );
        final ch = (json['customClockHour'] as num?)?.toInt() ?? 9;
        final cm = (json['customClockMinute'] as num?)?.toInt() ?? 41;
        _customClockTime = TimeOfDay(hour: ch.clamp(0, 23), minute: cm.clamp(0, 59));
        _use24HourClock = (json['use24HourClock'] as bool?) ?? false;
        _showClockSeconds = (json['showClockSeconds'] as bool?) ?? false;
        _clockScale = ((json['clockScale'] as num?)?.toDouble() ?? 1.0).clamp(0.7, 1.35);
        _clockOpacity = ((json['clockOpacity'] as num?)?.toDouble() ?? 1.0).clamp(0.45, 1.0);
        _clockAlign = ClockAlign.values.firstWhere(
          (e) => e.name == json['clockAlign'],
          orElse: () => ClockAlign.center,
        );
        _clockDateFormat = ClockDateFormat.values.firstWhere(
          (e) => e.name == json['clockDateFormat'],
          orElse: () => ClockDateFormat.full,
        );
        _customClockBanner = (json['customClockBanner'] as String?) ?? '';
        _clockEffect = ClockEffect.values.firstWhere(
          (e) => e.name == json['clockEffect'],
          orElse: () => ClockEffect.shadow,
        );
        _parallaxEnabled = (json['parallaxEnabled'] as bool?) ?? true;
        _lockWidgetRow = LockWidgetRow.values.firstWhere(
          (e) => e.name == json['lockWidgetRow'],
          orElse: () => LockWidgetRow.iosClassic,
        );
        _notchStyle = NotchPreviewStyle.values.firstWhere(
          (e) => e.name == json['notchStyle'],
          orElse: () => NotchPreviewStyle.dynamicIsland,
        );
        _clockTint = json['clockTint'] != null
            ? Color((json['clockTint'] as num).toInt())
            : null;
        _pairBlurHome = (json['pairBlurHome'] as bool?) ?? true;

        if (json['favoriteIds'] is List) {
          _favoriteIds
            ..clear()
            ..addAll((json['favoriteIds'] as List).map((e) => e.toString()));
        }
        if (json['savedSetIds'] is List) {
          _savedSetIds
            ..clear()
            ..addAll((json['savedSetIds'] as List).map((e) => e.toString()));
        }
        if (json['recentIds'] is List) {
          _recentIds
            ..clear()
            ..addAll((json['recentIds'] as List).map((e) => e.toString()));
        }
        if (json['downloadedIds'] is List) {
          _downloadedIds
            ..clear()
            ..addAll((json['downloadedIds'] as List).map((e) => e.toString()));
        }

        _rotationFrequency = RotationFrequency.values.firstWhere(
          (e) => e.name == json['rotationFrequency'],
          orElse: () => RotationFrequency.off,
        );
        _rotationTarget = WallpaperTarget.values.firstWhere(
          (e) => e.name == json['rotationTarget'],
          orElse: () => WallpaperTarget.both,
        );
        _rotationSetId = (json['rotationSetId'] as String?) ?? 'set_quiet_arch';
        _activeWallpaperId = (json['activeWallpaperId'] as String?) ?? 'min_arch';

        if (json['collections'] is List) {
          _collections
            ..clear()
            ..addAll(
              (json['collections'] as List)
                  .whereType<Map<String, dynamic>>()
                  .map(UserCollection.fromJson),
            );
        }

        if (json['customWallpapers'] is List) {
          _customWallpapers.clear();
          for (final entry in json['customWallpapers'] as List) {
            if (entry is! Map<String, dynamic>) continue;
            Uint8List? bytes;
            final localFile = entry['localFileName'] as String?;
            if (localFile != null && WallpaperPlatformService.isAndroid) {
              bytes = await WallpaperPlatformService.readCustomFile(localFile);
            }
            final item = WallpaperItem.fromCustomJson(entry, imageBytes: bytes);
            if (item != null) {
              _customWallpapers.add(item);
            }
          }
        }
      } catch (e) {
        debugPrint('AppState hydrate failed: $e');
      }
    }

    _invalidateAllCache();
    _hydrated = true;
    notifyListeners();
  }

  void _persist() {
    final prefs = _prefs;
    if (prefs == null) return;
    try {
      final payload = <String, dynamic>{
        'onboardingCompleted': _onboardingCompleted,
        'designId': _designId.name,
        'cornerStyle': _cornerStyle.name,
        'gridDensity': _gridDensity.name,
        'clockStyle': _clockStyle.name,
        'clockFont': _clockFont.name,
        'clockTimeMode': _clockTimeMode.name,
        'customClockHour': _customClockTime.hour,
        'customClockMinute': _customClockTime.minute,
        'use24HourClock': _use24HourClock,
        'showClockSeconds': _showClockSeconds,
        'clockScale': _clockScale,
        'clockOpacity': _clockOpacity,
        'clockAlign': _clockAlign.name,
        'clockDateFormat': _clockDateFormat.name,
        'customClockBanner': _customClockBanner,
        'clockEffect': _clockEffect.name,
        'parallaxEnabled': _parallaxEnabled,
        'lockWidgetRow': _lockWidgetRow.name,
        'notchStyle': _notchStyle.name,
        'clockTint': _clockTint?.toARGB32(),
        'pairBlurHome': _pairBlurHome,
        'favoriteIds': _favoriteIds.toList(growable: false),
        'savedSetIds': _savedSetIds.toList(growable: false),
        'recentIds': _recentIds,
        'downloadedIds': _downloadedIds,
        'rotationFrequency': _rotationFrequency.name,
        'rotationTarget': _rotationTarget.name,
        'rotationSetId': _rotationSetId,
        'activeWallpaperId': _activeWallpaperId,
        'collections': _collections.map((c) => c.toJson()).toList(growable: false),
        'customWallpapers': _customWallpapers
            .where((w) =>
                w.procedural != null ||
                w.scene3d != null ||
                w.assetPath != null ||
                w.localFileName != null)
            .map((w) => w.toCustomJson())
            .toList(growable: false),
      };
      prefs.setString(_prefsKey, jsonEncode(payload));
    } catch (e) {
      debugPrint('AppState persist skipped: $e');
    }
  }

  void completeOnboarding() {
    _onboardingCompleted = true;
    _persist();
    notifyListeners();
  }

  void resetOnboarding() {
    _onboardingCompleted = false;
    _persist();
    notifyListeners();
  }

  void loadMore({int step = 48}) {
    _visibleLimit += step;
    notifyListeners();
  }

  void setDesignTheme(AppDesignId id, {bool adoptDefaultCorners = false}) {
    _designId = id;
    if (adoptDefaultCorners) {
      _cornerStyle = AppDesignTheme.byId(id).defaultCornerStyle;
    }
    _persist();
    notifyListeners();
  }

  void cycleDesignTheme() {
    final themes = AppDesignTheme.all;
    final idx = themes.indexWhere((t) => t.id == _designId);
    _designId = themes[(idx + 1) % themes.length].id;
    _persist();
    notifyListeners();
  }

  void setCornerStyle(CornerStyle style) {
    _cornerStyle = style;
    _persist();
    notifyListeners();
  }

  void setGridDensity(GridDensity density) {
    _gridDensity = density;
    _persist();
    notifyListeners();
  }

  void setClockStyle(ClockStyle style) {
    _clockStyle = style;
    _persist();
    notifyListeners();
  }

  void setClockFont(ClockFontFamily font) {
    _clockFont = font;
    _persist();
    notifyListeners();
  }

  void setClockTimeMode(ClockTimeMode mode) {
    _clockTimeMode = mode;
    _persist();
    notifyListeners();
  }

  void setCustomClockTime(TimeOfDay time) {
    _customClockTime = time;
    _clockTimeMode = ClockTimeMode.custom;
    _persist();
    notifyListeners();
  }

  void setUse24HourClock(bool value) {
    _use24HourClock = value;
    _persist();
    notifyListeners();
  }

  void setShowClockSeconds(bool value) {
    _showClockSeconds = value;
    _persist();
    notifyListeners();
  }

  void setClockScale(double value) {
    _clockScale = value.clamp(0.7, 1.35);
    _persist();
    notifyListeners();
  }

  void setClockOpacity(double value) {
    _clockOpacity = value.clamp(0.45, 1.0);
    _persist();
    notifyListeners();
  }

  void setClockAlign(ClockAlign align) {
    _clockAlign = align;
    _persist();
    notifyListeners();
  }

  void setClockDateFormat(ClockDateFormat format) {
    _clockDateFormat = format;
    _persist();
    notifyListeners();
  }

  void setCustomClockBanner(String text) {
    _customClockBanner = text;
    _persist();
    notifyListeners();
  }

  void setClockEffect(ClockEffect effect) {
    _clockEffect = effect;
    _persist();
    notifyListeners();
  }

  void setParallaxEnabled(bool value) {
    _parallaxEnabled = value;
    _persist();
    notifyListeners();
  }

  void setLockWidgetRow(LockWidgetRow row) {
    _lockWidgetRow = row;
    _persist();
    notifyListeners();
  }

  void setNotchStyle(NotchPreviewStyle style) {
    _notchStyle = style;
    _persist();
    notifyListeners();
  }

  void setClockTint(Color? color) {
    _clockTint = color;
    _persist();
    notifyListeners();
  }

  void setPairBlurHome(bool value) {
    _pairBlurHome = value;
    _persist();
    notifyListeners();
  }

  void setCategory(WallpaperCategory category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    _visibleLimit = 48;
    _invalidateFilterCache();
    notifyListeners();
  }

  void toggleTone(ColorTone tone) {
    _selectedTone = _selectedTone == tone ? null : tone;
    _visibleLimit = 48;
    _invalidateFilterCache();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _visibleLimit = 48;
    _invalidateFilterCache();
    notifyListeners();
  }

  void clearFilters() {
    _selectedCategory = WallpaperCategory.all;
    _selectedTone = null;
    _searchQuery = '';
    _visibleLimit = 48;
    _invalidateFilterCache();
    notifyListeners();
  }

  void toggleFavorite(String id) {
    if (!_favoriteIds.add(id)) {
      _favoriteIds.remove(id);
    }
    _invalidateRecCache();
    _persist();
    notifyListeners();
  }

  void toggleSavedSet(String setId) {
    if (!_savedSetIds.add(setId)) {
      _savedSetIds.remove(setId);
    }
    _persist();
    notifyListeners();
  }

  void saveAllFromSet(WallpaperSet set) {
    _savedSetIds.add(set.id);
    for (final id in set.wallpaperIds) {
      _favoriteIds.add(id);
    }
    _invalidateRecCache();
    _persist();
    notifyListeners();
  }

  void recordRecent(String id) {
    _recentIds.remove(id);
    _recentIds.insert(0, id);
    if (_recentIds.length > 18) {
      _recentIds.removeLast();
    }
    _invalidateRecCache();
    _persist();
    notifyListeners();
  }

  void recordDownload(String id) {
    _downloadedIds.remove(id);
    _downloadedIds.insert(0, id);
    if (_downloadedIds.length > 60) {
      _downloadedIds.removeLast();
    }
    _persist();
    notifyListeners();
  }

  void createCollection(String name, {List<String> initialIds = const []}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final col = UserCollection(
      id: 'col_${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      wallpaperIds: List<String>.from(initialIds),
      createdAt: DateTime.now(),
    );
    _collections.insert(0, col);
    _persist();
    notifyListeners();
  }

  void renameCollection(String collectionId, String newName) {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    final idx = _collections.indexWhere((c) => c.id == collectionId);
    if (idx < 0) return;
    _collections[idx] = _collections[idx].copyWith(name: trimmed);
    _persist();
    notifyListeners();
  }

  void deleteCollection(String collectionId) {
    _collections.removeWhere((c) => c.id == collectionId);
    _persist();
    notifyListeners();
  }

  void toggleItemInCollection(String collectionId, String wallpaperId) {
    final idx = _collections.indexWhere((c) => c.id == collectionId);
    if (idx < 0) return;
    final current = List<String>.from(_collections[idx].wallpaperIds);
    if (current.contains(wallpaperId)) {
      current.remove(wallpaperId);
    } else {
      current.insert(0, wallpaperId);
    }
    _collections[idx] = _collections[idx].copyWith(wallpaperIds: current);
    _persist();
    notifyListeners();
  }

  void addCustomWallpaper(WallpaperItem item) {
    _customWallpapers.insert(0, item);
    _favoriteIds.add(item.id);
    _invalidateAllCache();
    _persist();
    notifyListeners();
  }

  void updateCustomWallpaper(WallpaperItem item) {
    final idx = _customWallpapers.indexWhere((w) => w.id == item.id);
    if (idx >= 0) {
      _customWallpapers[idx] = item;
    } else {
      _customWallpapers.insert(0, item);
      _favoriteIds.add(item.id);
    }
    _invalidateAllCache();
    _persist();
    notifyListeners();
  }

  Future<void> removeCustomWallpaper(String id) async {
    final idx = _customWallpapers.indexWhere((w) => w.id == id);
    if (idx < 0) return;
    final removed = _customWallpapers.removeAt(idx);
    _favoriteIds.remove(id);
    _recentIds.remove(id);
    _downloadedIds.remove(id);
    for (var i = 0; i < _collections.length; i++) {
      if (_collections[i].wallpaperIds.contains(id)) {
        final next = List<String>.from(_collections[i].wallpaperIds)..remove(id);
        _collections[i] = _collections[i].copyWith(wallpaperIds: next);
      }
    }
    if (removed.localFileName != null) {
      await WallpaperPlatformService.deleteCustomFile(removed.localFileName!);
    }
    _invalidateAllCache();
    _persist();
    notifyListeners();
  }

  Future<WallpaperPlatformResult> setRotationFrequency(
    RotationFrequency frequency,
  ) async {
    _rotationFrequency = frequency;
    _persist();
    notifyListeners();
    return syncAutoRotateSchedule();
  }

  Future<WallpaperPlatformResult> setRotationTarget(WallpaperTarget target) async {
    _rotationTarget = target;
    _persist();
    notifyListeners();
    if (_rotationFrequency != RotationFrequency.off) {
      return syncAutoRotateSchedule();
    }
    return WallpaperPlatformResult(
      appliedNatively: true,
      message: 'Rotation target set to ${target.label}',
    );
  }

  Future<WallpaperPlatformResult> setRotationSet(String setId) async {
    _rotationSetId = setId;
    _persist();
    notifyListeners();
    if (_rotationFrequency != RotationFrequency.off) {
      return syncAutoRotateSchedule();
    }
    return const WallpaperPlatformResult(
      appliedNatively: true,
      message: 'Rotation pack updated',
    );
  }

  Future<WallpaperPlatformResult> syncAutoRotateSchedule() async {
    WallpaperSet? set;
    for (final s in WallpaperCatalog.sets) {
      if (s.id == _rotationSetId) {
        set = s;
        break;
      }
    }
    final assetPaths = <String>[];
    final customFiles = <String>[];
    if (set != null) {
      for (final id in set.wallpaperIds) {
        final item = WallpaperCatalog.byId(id, _customWallpapers);
        if (item == null) continue;
        if (item.assetPath != null) assetPaths.add(item.assetPath!);
        if (item.localFileName != null) customFiles.add(item.localFileName!);
      }
    }
    return WallpaperPlatformService.scheduleAutoRotate(
      frequency: _rotationFrequency.name,
      target: _rotationTarget.name,
      assetPaths: assetPaths,
      customFiles: customFiles,
    );
  }

  Future<WallpaperPlatformResult> rotateNow() => WallpaperPlatformService.rotateNow();

  void setActiveWallpaper(String id) {
    _activeWallpaperId = id;
    _persist();
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in context.');
    return scope!.notifier!;
  }
}
