import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:prismwall/data/wallpaper_catalog.dart';
import 'package:prismwall/models/wallpaper_item.dart';
import 'package:prismwall/state/app_state.dart';
import 'package:prismwall/theme/app_design_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Catalog contains 2,134 unique wallpapers and valid featured 3D items', () {
    final walls = WallpaperCatalog.wallpapers;
    expect(walls.length, 2134);
    final ids = walls.map((w) => w.id).toSet();
    expect(ids.length, walls.length);

    final state = AppState(initialOnboardingDone: true);
    addTearDown(state.dispose);
    final featuredIds = state.featuredWallpapers.map((w) => w.id).toSet();
    expect(featuredIds.contains('s3d_0001'), isTrue);
    expect(featuredIds.contains('s3d_0002'), isTrue);
  });

  test('PhotoEditSettings and Scene3DConfig JSON round-trip accurately', () {
    const edits = PhotoEditSettings(
      scale: 1.45,
      offsetX: 12.5,
      offsetY: -18.0,
      quarterTurns: 2,
      flipHorizontal: true,
      preset: PhotoFilterPreset.tealOrange,
      brightness: 0.12,
      contrast: 1.24,
      saturation: 1.35,
      warmth: 0.18,
      vignette: 0.35,
      frameStyle: WallpaperFrameStyle.polaroid,
      captionText: 'PrismWall 2.0',
      captionStyle: CaptionStyle.editorialSerif,
      useDarkInk: true,
    );
    final decoded = PhotoEditSettings.fromJson(edits.toJson());
    expect(decoded.scale, closeTo(1.45, 0.001));
    expect(decoded.offsetX, closeTo(12.5, 0.001));
    expect(decoded.offsetY, closeTo(-18.0, 0.001));
    expect(decoded.quarterTurns, 2);
    expect(decoded.flipHorizontal, isTrue);
    expect(decoded.preset, PhotoFilterPreset.tealOrange);
    expect(decoded.frameStyle, WallpaperFrameStyle.polaroid);
    expect(decoded.captionText, 'PrismWall 2.0');
    expect(decoded.captionStyle, CaptionStyle.editorialSerif);
    expect(decoded.useDarkInk, isTrue);

    expect(edits.buildColorMatrix().length, 20);

    const scene = Scene3DConfig(
      type: Scene3DType.hyperTunnel,
      colors: [Color(0xFF000000), Color(0xFF00FFFF), Color(0xFFFF00FF)],
      renderMode: Scene3DRenderMode.glass,
      zoom: 1.25,
      glow: 0.9,
      autoOrbit: false,
    );
    final decodedScene = Scene3DConfig.fromJson(scene.toJson());
    expect(decodedScene.type, Scene3DType.hyperTunnel);
    expect(decodedScene.renderMode, Scene3DRenderMode.glass);
    expect(decodedScene.zoom, closeTo(1.25, 0.001));
    expect(decodedScene.autoOrbit, isFalse);
    expect(decodedScene.colors.length, 3);
  });

  test('AppState persists theme, clock, favorites, downloads, collections, and custom designs', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final state = AppState();
    await state.loadFromPrefs(prefs);
    expect(state.onboardingCompleted, isFalse);

    state.completeOnboarding();
    state.setDesignTheme(AppDesignId.botanical);
    state.setClockStyle(ClockStyle.neon);
    state.setClockFont(ClockFontFamily.mono);
    state.setCustomClockBanner('Hello 2027');
    state.toggleFavorite('s3d_0001');
    state.recordDownload('min_arch');
    state.createCollection('OLED Focus', initialIds: ['amoled_prism']);
    final colId = state.collections.first.id;
    state.toggleItemInCollection(colId, 's3d_0001');
    state.addCustomWallpaper(
      const WallpaperItem(
        id: 'custom_test_1',
        title: 'Test Mesh',
        subtitle: 'Unit test',
        category: WallpaperCategory.abstract3d,
        tones: [ColorTone.dark],
        palette: [Color(0xFF000000), Color(0xFF22D3EE)],
        setId: 'custom',
        isLightTop: false,
        description: 'Generated for unit test',
        procedural: ProceduralWallpaperConfig(
          pattern: ProceduralPattern.meshAura,
          colors: [Color(0xFF000000), Color(0xFF22D3EE)],
          seed: 99,
        ),
      ),
    );
    state.dispose();

    // Hydrate a brand-new AppState instance from the same prefs
    final restored = AppState();
    addTearDown(restored.dispose);
    await restored.loadFromPrefs(prefs);

    expect(restored.onboardingCompleted, isTrue);
    expect(restored.designId, AppDesignId.botanical);
    expect(restored.clockStyle, ClockStyle.neon);
    expect(restored.clockFont, ClockFontFamily.mono);
    expect(restored.customClockBanner, 'Hello 2027');
    expect(restored.isFavorite('s3d_0001'), isTrue);
    expect(restored.isDownloaded('min_arch'), isTrue);
    expect(restored.collections.length, 1);
    expect(restored.collections.first.name, 'OLED Focus');
    expect(restored.collections.first.wallpaperIds, contains('amoled_prism'));
    expect(restored.collections.first.wallpaperIds, contains('s3d_0001'));
    expect(restored.customWallpapers.any((w) => w.id == 'custom_test_1'), isTrue);
  });

  test('Daily pick, Smart Match recommendations, hex color search, and collection CRUD work', () {
    final state = AppState(initialOnboardingDone: true);
    addTearDown(state.dispose);

    final daily = state.dailyWallpaper;
    expect(daily.id, isNotEmpty);

    final recs = state.recommendedWallpapers;
    expect(recs, isNotEmpty);
    expect(recs.any((w) => state.favoriteIds.contains(w.id)), isFalse);

    state.setSearchQuery('#1E2228');
    expect(state.filteredWallpapers, isNotEmpty);
    state.clearFilters();

    state.createCollection('Morning Calm');
    final col = state.collections.first;
    state.renameCollection(col.id, 'Evening Calm');
    expect(state.collections.first.name, 'Evening Calm');
    state.deleteCollection(col.id);
    expect(state.collections, isEmpty);
  });
}
