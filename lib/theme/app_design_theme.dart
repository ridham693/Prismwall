import 'package:material_ui/material_ui.dart';

enum AppDesignId {
  obsidian,
  amoled,
  editorial,
  botanical,
}

enum CornerStyle {
  sharp,
  balanced,
  soft,
}

enum GridDensity {
  gallery,
  compact,
  editorial,
}

enum ClockStyle {
  minimal,
  stacked,
  serif,
  pill,
  rounded,
  outline,
  analog,
  neon,
}

enum ClockFontFamily {
  clean,
  serif,
  mono,
  poster,
  rounded,
}

enum ClockTimeMode {
  live,
  preset,
  custom,
}

enum ClockDateFormat {
  full,
  short,
  numeric,
  customText,
}

enum ClockEffect {
  none,
  shadow,
  glow,
  glass,
}

enum ClockAlign {
  left,
  center,
  right,
}

enum LockWidgetRow {
  none,
  weatherBattery,
  calendarSteps,
  iosClassic,
}

enum NotchPreviewStyle {
  none,
  dynamicIsland,
  punchHole,
}

extension CornerStyleX on CornerStyle {
  String get label => switch (this) {
        CornerStyle.sharp => 'Sharp',
        CornerStyle.balanced => 'Balanced',
        CornerStyle.soft => 'Soft',
      };

  double get cardRadius => switch (this) {
        CornerStyle.sharp => 8,
        CornerStyle.balanced => 18,
        CornerStyle.soft => 28,
      };

  double get chipRadius => switch (this) {
        CornerStyle.sharp => 6,
        CornerStyle.balanced => 14,
        CornerStyle.soft => 24,
      };
}

extension GridDensityX on GridDensity {
  String get label => switch (this) {
        GridDensity.gallery => 'Gallery',
        GridDensity.compact => 'Compact',
        GridDensity.editorial => 'Editorial',
      };

  int get crossAxisCount => switch (this) {
        GridDensity.gallery => 2,
        GridDensity.compact => 3,
        GridDensity.editorial => 1,
      };
}

extension ClockStyleX on ClockStyle {
  String get label => switch (this) {
        ClockStyle.minimal => 'Minimal',
        ClockStyle.stacked => 'Stacked',
        ClockStyle.serif => 'Serif',
        ClockStyle.pill => 'Glass',
        ClockStyle.rounded => 'iOS Soft',
        ClockStyle.outline => 'Outline',
        ClockStyle.analog => 'Analog',
        ClockStyle.neon => 'Neon',
      };
}

extension ClockFontFamilyX on ClockFontFamily {
  String get label => switch (this) {
        ClockFontFamily.clean => 'Clean',
        ClockFontFamily.serif => 'Editorial',
        ClockFontFamily.mono => 'Mono',
        ClockFontFamily.poster => 'Poster',
        ClockFontFamily.rounded => 'Soft',
      };

  String? get fontFamily => switch (this) {
        ClockFontFamily.clean => null,
        ClockFontFamily.serif => 'Georgia',
        ClockFontFamily.mono => 'monospace',
        ClockFontFamily.poster => null,
        ClockFontFamily.rounded => null,
      };

  FontWeight adjustWeight(FontWeight base) => switch (this) {
        ClockFontFamily.poster => FontWeight.w900,
        ClockFontFamily.rounded => FontWeight.w700,
        ClockFontFamily.mono => FontWeight.w600,
        _ => base,
      };

  double adjustSpacing(double base) => switch (this) {
        ClockFontFamily.poster => base - 0.8,
        ClockFontFamily.mono => base + 1.8,
        ClockFontFamily.serif => base + 0.8,
        _ => base,
      };
}

extension ClockTimeModeX on ClockTimeMode {
  String get label => switch (this) {
        ClockTimeMode.live => 'Live',
        ClockTimeMode.preset => '09:41',
        ClockTimeMode.custom => 'Custom',
      };
}

extension ClockDateFormatX on ClockDateFormat {
  String get label => switch (this) {
        ClockDateFormat.full => 'Full',
        ClockDateFormat.short => 'Short',
        ClockDateFormat.numeric => 'Date',
        ClockDateFormat.customText => 'Text',
      };
}

extension ClockEffectX on ClockEffect {
  String get label => switch (this) {
        ClockEffect.none => 'Clean',
        ClockEffect.shadow => 'Shadow',
        ClockEffect.glow => 'Glow',
        ClockEffect.glass => 'Glass',
      };
}

extension ClockAlignX on ClockAlign {
  String get label => switch (this) {
        ClockAlign.left => 'Left',
        ClockAlign.center => 'Center',
        ClockAlign.right => 'Right',
      };

  CrossAxisAlignment get crossAxis => switch (this) {
        ClockAlign.left => CrossAxisAlignment.start,
        ClockAlign.center => CrossAxisAlignment.center,
        ClockAlign.right => CrossAxisAlignment.end,
      };
}

extension LockWidgetRowX on LockWidgetRow {
  String get label => switch (this) {
        LockWidgetRow.none => 'Off',
        LockWidgetRow.weatherBattery => 'Weather',
        LockWidgetRow.calendarSteps => 'Fitness',
        LockWidgetRow.iosClassic => 'iOS Row',
      };
}

extension NotchPreviewStyleX on NotchPreviewStyle {
  String get label => switch (this) {
        NotchPreviewStyle.none => 'Full',
        NotchPreviewStyle.dynamicIsland => 'Island',
        NotchPreviewStyle.punchHole => 'Android',
      };
}

@immutable
class AppDesignTheme {
  const AppDesignTheme({
    required this.id,
    required this.name,
    required this.tagline,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.accent,
    required this.accentForeground,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.navSurface,
    required this.outerCanvas,
    required this.swatch,
    required this.defaultCornerStyle,
  });

  final AppDesignId id;
  final String name;
  final String tagline;
  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color accent;
  final Color accentForeground;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color navSurface;
  final Color outerCanvas;

  Color get accentSoft => accent.withValues(alpha: 0.16);
  Color get textTertiary => textSecondary.withValues(alpha: 0.72);
  final List<Color> swatch;
  final CornerStyle defaultCornerStyle;

  bool get isDark => brightness == Brightness.dark;

  ThemeData toMaterialTheme(CornerStyle cornerStyle) {
    final radius = BorderRadius.circular(cornerStyle.chipRadius);
    final scheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: accentForeground,
      secondary: surfaceElevated,
      onSecondary: textPrimary,
      error: const Color(0xFFD9534F),
      onError: Colors.white,
      surface: surface,
      onSurface: textPrimary,
      outline: border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      splashFactory: InkSparkle.splashFactory,
      dividerColor: border,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      textTheme: TextTheme(
        displayLarge: TextStyle(
          color: textPrimary,
          fontSize: 32,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.9,
          height: 1.08,
        ),
        headlineMedium: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          height: 1.15,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
        titleMedium: TextStyle(
          color: textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
        bodyMedium: TextStyle(
          color: textSecondary,
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
        labelMedium: TextStyle(
          color: textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
        labelSmall: TextStyle(
          color: textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 92),
        backgroundColor: isDark ? const Color(0xFF1F2329) : const Color(0xFF1E1D1B),
        contentTextStyle: const TextStyle(
          color: Color(0xFFF6F5F2),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    );
  }

  static const AppDesignTheme obsidian = AppDesignTheme(
    id: AppDesignId.obsidian,
    name: 'Obsidian',
    tagline: 'Velvet slate & warm champagne',
    brightness: Brightness.dark,
    background: Color(0xFF0D0F12),
    surface: Color(0xFF15181D),
    surfaceElevated: Color(0xFF1E2229),
    accent: Color(0xFFE2C391),
    accentForeground: Color(0xFF17130C),
    textPrimary: Color(0xFFF3F1EC),
    textSecondary: Color(0xFF989DA6),
    border: Color(0x1FFFFFFF),
    navSurface: Color(0xE816191F),
    outerCanvas: Color(0xFF07080A),
    swatch: [Color(0xFF0D0F12), Color(0xFF1E2229), Color(0xFFE2C391)],
    defaultCornerStyle: CornerStyle.balanced,
  );

  static const AppDesignTheme amoled = AppDesignTheme(
    id: AppDesignId.amoled,
    name: 'AMOLED Pure',
    tagline: 'True pitch black & glacier teal',
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF0B0D0F),
    surfaceElevated: Color(0xFF14181B),
    accent: Color(0xFF4FD1C5),
    accentForeground: Color(0xFF041C1A),
    textPrimary: Color(0xFFF5F9F9),
    textSecondary: Color(0xFF839296),
    border: Color(0x22FFFFFF),
    navSurface: Color(0xEC0B0D0F),
    outerCanvas: Color(0xFF040506),
    swatch: [Color(0xFF000000), Color(0xFF14181B), Color(0xFF4FD1C5)],
    defaultCornerStyle: CornerStyle.sharp,
  );

  static const AppDesignTheme editorial = AppDesignTheme(
    id: AppDesignId.editorial,
    name: 'Paper Studio',
    tagline: 'Warm cotton gallery & terracotta',
    brightness: Brightness.light,
    background: Color(0xFFF5F2EC),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFEBE6DC),
    accent: Color(0xFFB85D43),
    accentForeground: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1C1B19),
    textSecondary: Color(0xFF6B655B),
    border: Color(0x181C1B19),
    navSurface: Color(0xF0FFFFFF),
    outerCanvas: Color(0xFFE5E0D6),
    swatch: [Color(0xFFF5F2EC), Color(0xFFFFFFFF), Color(0xFFB85D43)],
    defaultCornerStyle: CornerStyle.balanced,
  );

  static const AppDesignTheme botanical = AppDesignTheme(
    id: AppDesignId.botanical,
    name: 'Botanical',
    tagline: 'Deep pine forest & misty sage',
    brightness: Brightness.dark,
    background: Color(0xFF0E1512),
    surface: Color(0xFF15201B),
    surfaceElevated: Color(0xFF1D2C25),
    accent: Color(0xFF95C5AE),
    accentForeground: Color(0xFF0A1B13),
    textPrimary: Color(0xFFEFF5F1),
    textSecondary: Color(0xFF8DA398),
    border: Color(0x1FEFF5F1),
    navSurface: Color(0xE8131D19),
    outerCanvas: Color(0xFF080D0B),
    swatch: [Color(0xFF0E1512), Color(0xFF1D2C25), Color(0xFF95C5AE)],
    defaultCornerStyle: CornerStyle.soft,
  );

  static const List<AppDesignTheme> all = [
    obsidian,
    editorial,
    amoled,
    botanical,
  ];

  static AppDesignTheme byId(AppDesignId id) {
    return all.firstWhere((theme) => theme.id == id, orElse: () => obsidian);
  }
}
