import 'package:material_ui/material_ui.dart';

import '../data/wallpaper_catalog.dart';
import '../models/wallpaper_item.dart';
import '../theme/app_design_theme.dart';

enum RotationFrequency {
  off,
  hourly,
  daily,
  onUnlock,
}

extension RotationFrequencyX on RotationFrequency {
  String get label => switch (this) {
        RotationFrequency.off => 'Off',
        RotationFrequency.hourly => 'Every Hour',
        RotationFrequency.daily => 'Daily',
        RotationFrequency.onUnlock => 'Each Unlock',
      };
}

class AppState extends ChangeNotifier {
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
  final List<WallpaperItem> _customWallpapers = [];

  RotationFrequency _rotationFrequency = RotationFrequency.daily;
  String _rotationSetId = 'set_quiet_arch';
  String? _activeWallpaperId = 'min_arch';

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
  List<WallpaperItem> get customWallpapers => List.unmodifiable(_customWallpapers);

  RotationFrequency get rotationFrequency => _rotationFrequency;
  String get rotationSetId => _rotationSetId;
  String? get activeWallpaperId => _activeWallpaperId;

  List<WallpaperItem> get allWallpapers => [
        ..._customWallpapers,
        ...WallpaperCatalog.wallpapers,
      ];

  List<WallpaperItem> get featuredWallpapers =>
      WallpaperCatalog.featuredArtworks.where((w) => w.isFeatured).toList(growable: false);

  List<WallpaperItem> get filteredWallpapers {
    final query = _searchQuery.trim().toLowerCase();
    return allWallpapers.where((w) {
      if (_selectedCategory != WallpaperCategory.all && w.category != _selectedCategory) {
        return false;
      }
      if (_selectedTone != null && !w.tones.contains(_selectedTone)) {
        return false;
      }
      if (query.isNotEmpty) {
        final haystack =
            '${w.title} ${w.subtitle} ${w.category.label} ${w.artist} ${w.description}'
                .toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList(growable: false);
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

  bool isFavorite(String id) => _favoriteIds.contains(id);
  bool isSetSaved(String id) => _savedSetIds.contains(id);

  void loadMore({int step = 48}) {
    _visibleLimit += step;
    notifyListeners();
  }

  void setDesignTheme(AppDesignId id, {bool adoptDefaultCorners = false}) {
    _designId = id;
    if (adoptDefaultCorners) {
      _cornerStyle = AppDesignTheme.byId(id).defaultCornerStyle;
    }
    notifyListeners();
  }

  void cycleDesignTheme() {
    final themes = AppDesignTheme.all;
    final idx = themes.indexWhere((t) => t.id == _designId);
    _designId = themes[(idx + 1) % themes.length].id;
    notifyListeners();
  }

  void setCornerStyle(CornerStyle style) {
    _cornerStyle = style;
    notifyListeners();
  }

  void setGridDensity(GridDensity density) {
    _gridDensity = density;
    notifyListeners();
  }

  void setClockStyle(ClockStyle style) {
    _clockStyle = style;
    notifyListeners();
  }

  void setClockFont(ClockFontFamily font) {
    _clockFont = font;
    notifyListeners();
  }

  void setClockTimeMode(ClockTimeMode mode) {
    _clockTimeMode = mode;
    notifyListeners();
  }

  void setCustomClockTime(TimeOfDay time) {
    _customClockTime = time;
    _clockTimeMode = ClockTimeMode.custom;
    notifyListeners();
  }

  void setUse24HourClock(bool value) {
    _use24HourClock = value;
    notifyListeners();
  }

  void setShowClockSeconds(bool value) {
    _showClockSeconds = value;
    notifyListeners();
  }

  void setClockScale(double value) {
    _clockScale = value.clamp(0.7, 1.35);
    notifyListeners();
  }

  void setClockOpacity(double value) {
    _clockOpacity = value.clamp(0.45, 1.0);
    notifyListeners();
  }

  void setClockAlign(ClockAlign align) {
    _clockAlign = align;
    notifyListeners();
  }

  void setClockDateFormat(ClockDateFormat format) {
    _clockDateFormat = format;
    notifyListeners();
  }

  void setCustomClockBanner(String text) {
    _customClockBanner = text;
    notifyListeners();
  }

  void setClockEffect(ClockEffect effect) {
    _clockEffect = effect;
    notifyListeners();
  }

  void setParallaxEnabled(bool value) {
    _parallaxEnabled = value;
    notifyListeners();
  }

  void setLockWidgetRow(LockWidgetRow row) {
    _lockWidgetRow = row;
    notifyListeners();
  }

  void setNotchStyle(NotchPreviewStyle style) {
    _notchStyle = style;
    notifyListeners();
  }

  void setClockTint(Color? color) {
    _clockTint = color;
    notifyListeners();
  }

  void setPairBlurHome(bool value) {
    _pairBlurHome = value;
    notifyListeners();
  }

  void setCategory(WallpaperCategory category) {
    _selectedCategory = category;
    _visibleLimit = 48;
    notifyListeners();
  }

  void toggleTone(ColorTone tone) {
    _selectedTone = _selectedTone == tone ? null : tone;
    _visibleLimit = 48;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _visibleLimit = 48;
    notifyListeners();
  }

  void clearFilters() {
    _selectedCategory = WallpaperCategory.all;
    _selectedTone = null;
    _searchQuery = '';
    _visibleLimit = 48;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    if (!_favoriteIds.add(id)) {
      _favoriteIds.remove(id);
    }
    notifyListeners();
  }

  void toggleSavedSet(String setId) {
    if (!_savedSetIds.add(setId)) {
      _savedSetIds.remove(setId);
    }
    notifyListeners();
  }

  void saveAllFromSet(WallpaperSet set) {
    _savedSetIds.add(set.id);
    for (final id in set.wallpaperIds) {
      _favoriteIds.add(id);
    }
    notifyListeners();
  }

  void recordRecent(String id) {
    _recentIds.remove(id);
    _recentIds.insert(0, id);
    if (_recentIds.length > 12) {
      _recentIds.removeLast();
    }
    notifyListeners();
  }

  void addCustomWallpaper(WallpaperItem item) {
    _customWallpapers.insert(0, item);
    _favoriteIds.add(item.id);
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
    notifyListeners();
  }

  void setRotationFrequency(RotationFrequency frequency) {
    _rotationFrequency = frequency;
    notifyListeners();
  }

  void setRotationSet(String setId) {
    _rotationSetId = setId;
    notifyListeners();
  }

  void setActiveWallpaper(String id) {
    _activeWallpaperId = id;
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
