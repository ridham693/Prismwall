import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:prismwall/main.dart';
import 'package:prismwall/models/wallpaper_item.dart';
import 'package:prismwall/screens/photo_editor_screen.dart';
import 'package:prismwall/state/app_state.dart';
import 'package:prismwall/theme/app_design_theme.dart';

final Uint8List _tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

void main() {
  testWidgets('PrismWall explores, switches themes, creates custom design, and previews',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const PrismWallApp());
    await tester.pumpAndSettle();

    // Explore screen loads with title, gallery button, and theme indicator
    expect(find.text('PrismWall'), findsOneWidget);
    expect(find.byIcon(Icons.add_photo_alternate_outlined), findsOneWidget);
    expect(find.textContaining('Obsidian theme'), findsOneWidget);
    expect(find.text('Travertine Arch'), findsWidgets);

    // Filter to Anime category using the chip bar
    final animeChip = find.byKey(const Key('cat_anime'));
    await tester.ensureVisible(animeChip);
    await tester.tap(animeChip);
    await tester.pumpAndSettle();
    expect(find.text('Moonlit Torii'), findsWidgets);

    // Open full-screen preview and switch modes
    await tester.tap(find.text('Moonlit Torii').first);
    await tester.pumpAndSettle();
    expect(find.text('Set Wallpaper'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('24° Clear'), findsOneWidget);
    await tester.tap(find.text('Clean'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    // Navigate to Sets tab
    await tester.tap(find.byIcon(Icons.layers_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Style Sets'), findsOneWidget);
    expect(find.text('Auto-Rotate Schedule'), findsOneWidget);

    // Navigate to Studio tab, confirm gallery import card, and switch theme
    await tester.tap(find.byIcon(Icons.palette_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Design Studio'), findsOneWidget);
    expect(find.text('Add Photo from Gallery'), findsOneWidget);

    await tester.tap(find.text('Paper Studio'));
    await tester.pumpAndSettle();

    // Save a generated wallpaper from Studio
    final saveButton = find.text('Save Design');
    await tester.scrollUntilVisible(
      saveButton,
      300,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    // Navigate to Saved tab and verify custom design count increased
    await tester.tap(find.byIcon(Icons.bookmark_border_rounded));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 custom'), findsOneWidget);

    // Navigate back to Explore and confirm theme persisted & 2,134+ wallpapers loaded
    await tester.tap(find.byIcon(Icons.explore_outlined));
    await tester.pumpAndSettle();
    expect(find.textContaining('Paper Studio theme', skipOffstage: false), findsOneWidget);
    expect(find.textContaining('2135 designs', skipOffstage: false), findsOneWidget);
  });

  testWidgets('PhotoEditorScreen switches presets, adjust, effects, frames, and saves photo',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final appState = AppState();
    addTearDown(appState.dispose);

    await tester.pumpWidget(
      AppStateScope(
        state: appState,
        child: MaterialApp(
          theme: appState.designTheme.toMaterialTheme(CornerStyle.balanced),
          home: PhotoEditorScreen(
            imageBytes: _tinyPng,
            initialTitle: 'Beach Sunset',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Switch through presets, adjust, effects, text, and frame tabs
    expect(find.text('Warm Film'), findsOneWidget);
    await tester.tap(find.text('Golden'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Adjust'));
    await tester.pumpAndSettle();
    expect(find.text('Exposure'), findsOneWidget);
    expect(find.text('Tint'), findsOneWidget);
    expect(find.text('Fade'), findsOneWidget);

    await tester.tap(find.text('Effects'));
    await tester.pumpAndSettle();
    expect(find.text('Vignette'), findsOneWidget);
    expect(find.text('Color Wash'), findsOneWidget);

    await tester.tap(find.text('Text'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Stay Curious');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Serif'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Frame'));
    await tester.pumpAndSettle();
    final cinemaChip = find.text('Cinema');
    await tester.ensureVisible(cinemaChip);
    await tester.tap(cinemaChip);
    await tester.pumpAndSettle();

    // Toggle Before/After compare button
    await tester.tap(find.byIcon(Icons.compare_rounded));
    await tester.pumpAndSettle();
    expect(find.text('ORIGINAL'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.compare_rounded));
    await tester.pumpAndSettle();

    // Toggle Home screen preview mode
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('24° Clear'), findsOneWidget);

    // Save customized photo via dialog
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Save Wallpaper'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(appState.customWallpapers.length, 1);
    final saved = appState.customWallpapers.first;
    expect(saved.title, 'Beach Sunset');
    expect(saved.isUserPhoto, isTrue);
    expect(saved.photoEdits!.frameStyle.label, 'Cinema');
    expect(saved.photoEdits!.captionText, 'Stay Curious');
  });
}
