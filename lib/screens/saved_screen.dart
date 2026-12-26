import 'package:material_ui/material_ui.dart';

import '../data/wallpaper_catalog.dart';
import '../models/wallpaper_item.dart';
import '../services/gallery_picker_service.dart';
import '../state/app_state.dart';
import '../theme/app_design_theme.dart';
import '../widgets/wallpaper_artwork.dart';
import '../widgets/wallpaper_card.dart';
import 'wallpaper_preview_screen.dart';

enum _SavedTab {
  wallpapers,
  sets,
  custom,
}

class SavedScreen extends StatefulWidget {
  const SavedScreen({
    super.key,
    required this.onJumpToExplore,
    required this.onJumpToStudio,
  });

  final VoidCallback onJumpToExplore;
  final VoidCallback onJumpToStudio;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  _SavedTab _tab = _SavedTab.wallpapers;

  void _openPreview(WallpaperItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WallpaperPreviewScreen(item: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;
    final favorites = state.favoriteWallpapers;
    final savedSets = state.savedSets;
    final customs = state.customWallpapers;
    final recents = state.recentWallpapers;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Saved',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.9,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${favorites.length} wallpapers · ${savedSets.length} sets · ${customs.length} custom',
                    style: TextStyle(color: theme.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Segmented tabs
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: theme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: theme.border),
              ),
              child: Row(
                children: [
                  _TabPill(
                    label: 'Wallpapers',
                    selected: _tab == _SavedTab.wallpapers,
                    theme: theme,
                    onTap: () => setState(() => _tab = _SavedTab.wallpapers),
                  ),
                  _TabPill(
                    label: 'Sets',
                    selected: _tab == _SavedTab.sets,
                    theme: theme,
                    onTap: () => setState(() => _tab = _SavedTab.sets),
                  ),
                  _TabPill(
                    label: 'Custom',
                    selected: _tab == _SavedTab.custom,
                    theme: theme,
                    onTap: () => setState(() => _tab = _SavedTab.custom),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Recently viewed strip
        if (recents.isNotEmpty && _tab == _SavedTab.wallpapers) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'RECENTLY PREVIEWED',
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                itemCount: recents.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final item = recents[index];
                  return GestureDetector(
                    onTap: () => _openPreview(item),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: 68,
                        child: WallpaperArtwork(item: item),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
        // Tab contents
        switch (_tab) {
          _SavedTab.wallpapers => favorites.isEmpty
              ? SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(
                    icon: Icons.favorite_border_rounded,
                    title: 'No saved wallpapers yet',
                    subtitle: 'Tap the heart on any design to build your personal deck.',
                    actionLabel: 'Browse Explore',
                    theme: theme,
                    onAction: widget.onJumpToExplore,
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => WallpaperCard(
                        item: favorites[index],
                        onTap: () => _openPreview(favorites[index]),
                      ),
                      childCount: favorites.length,
                    ),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.62,
                    ),
                  ),
                ),
          _SavedTab.sets => savedSets.isEmpty
              ? SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(
                    icon: Icons.layers_outlined,
                    title: 'No saved style sets',
                    subtitle: 'Bookmark a curated set to keep matching wallpapers together.',
                    actionLabel: 'Explore Sets',
                    theme: theme,
                    onAction: widget.onJumpToExplore,
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                  sliver: SliverList.separated(
                    itemCount: savedSets.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final set = savedSets[index];
                      final items = WallpaperCatalog.itemsForSet(set);
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: theme.surface,
                          borderRadius: BorderRadius.circular(state.cornerStyle.cardRadius),
                          border: Border.all(color: theme.border),
                        ),
                        child: Row(
                          children: [
                            for (final item in items.take(3))
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: GestureDetector(
                                  onTap: () => _openPreview(item),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: SizedBox(
                                      width: 44,
                                      height: 70,
                                      child: WallpaperArtwork(item: item),
                                    ),
                                  ),
                                ),
                              ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    set.title,
                                    style: TextStyle(
                                      color: theme.textPrimary,
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    set.tagline,
                                    style: TextStyle(
                                      color: theme.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => state.toggleSavedSet(set.id),
                              icon: Icon(
                                Icons.bookmark_rounded,
                                color: theme.accent,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
          _SavedTab.custom => customs.isEmpty
              ? SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(
                    icon: Icons.add_photo_alternate_outlined,
                    title: 'Customize your own photo',
                    subtitle:
                        'Import any photo from your gallery to crop, color-grade, blur, frame, and preview on your lock screen.',
                    actionLabel: 'Add Photo from Gallery',
                    theme: theme,
                    onAction: () => GalleryPickerService.pickAndEdit(context),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => WallpaperCard(
                        item: customs[index],
                        onTap: () => _openPreview(customs[index]),
                      ),
                      childCount: customs.length,
                    ),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.62,
                    ),
                  ),
                ),
        },
      ],
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    required this.theme,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final AppDesignTheme theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? theme.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? theme.accentForeground : theme.textSecondary,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.theme,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final AppDesignTheme theme;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: theme.surface,
                shape: BoxShape.circle,
                border: Border.all(color: theme.border),
              ),
              child: Icon(icon, size: 26, color: theme.accent),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                color: theme.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.textSecondary, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: theme.accent,
                foregroundColor: theme.accentForeground,
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
              child: Text(actionLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}
