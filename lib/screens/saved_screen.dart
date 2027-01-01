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
  favorites,
  sets,
  collections,
  downloaded,
  custom,
}

extension _SavedTabX on _SavedTab {
  String get label => switch (this) {
        _SavedTab.favorites => 'Favorites',
        _SavedTab.sets => 'Sets',
        _SavedTab.collections => 'Collections',
        _SavedTab.downloaded => 'Downloads',
        _SavedTab.custom => 'Custom',
      };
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
  _SavedTab _tab = _SavedTab.favorites;

  void _openPreview(WallpaperItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WallpaperPreviewScreen(item: item),
      ),
    );
  }

  Future<void> _promptCreateOrRenameCollection({
    UserCollection? existing,
  }) async {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => _CollectionNameDialog(
        title: existing == null ? 'New Collection' : 'Rename Collection',
        initialValue: existing?.name ?? '',
        confirmLabel: existing == null ? 'Create' : 'Rename',
        theme: theme,
      ),
    );

    if (result == null || result.trim().isEmpty) return;
    if (existing == null) {
      state.createCollection(result);
    } else {
      state.renameCollection(existing.id, result);
    }
  }

  void _openCollectionDetail(UserCollection col) {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => ListenableBuilder(
        listenable: state,
        builder: (ctx, _) {
          final current = state.collections.firstWhere(
            (c) => c.id == col.id,
            orElse: () => col,
          );
          final items = state.collectionItems(current);
          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.78,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: theme.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            current.name,
                            style: TextStyle(
                              color: theme.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Rename',
                          onPressed: () =>
                              _promptCreateOrRenameCollection(existing: current),
                          icon: Icon(Icons.edit_outlined, color: theme.textSecondary),
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          onPressed: () {
                            state.deleteCollection(current.id);
                            Navigator.of(ctx).pop();
                          },
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFFF7A6B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text(
                            'Open any wallpaper and tap the collection button to add it here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: theme.textSecondary, fontSize: 13),
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: GridView.builder(
                          shrinkWrap: true,
                          itemCount: items.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 0.62,
                          ),
                          itemBuilder: (_, i) => WallpaperCard(
                            item: items[i],
                            compact: true,
                            onTap: () {
                              Navigator.of(ctx).pop();
                              _openPreview(items[i]);
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;
    final favorites = state.favoriteWallpapers;
    final savedSets = state.savedSets;
    final collections = state.collections;
    final downloaded = state.downloadedWallpapers;
    final customs = state.customWallpapers;
    final recents = state.recentWallpapers;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: Row(
                children: [
                  Expanded(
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
                          '${favorites.length} fav · ${collections.length} collections · ${downloaded.length} saved · ${customs.length} custom',
                          style: TextStyle(color: theme.textSecondary, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  if (_tab == _SavedTab.collections)
                    FilledButton.icon(
                      onPressed: () => _promptCreateOrRenameCollection(),
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.accent,
                        foregroundColor: theme.accentForeground,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 17),
                      label: const Text(
                        'New',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        // Scrollable tab strip
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Row(
              children: [
                for (final tab in _SavedTab.values) ...[
                  GestureDetector(
                    onTap: () => setState(() => _tab = tab),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        color: _tab == tab ? theme.accent : theme.surface,
                        borderRadius:
                            BorderRadius.circular(state.cornerStyle.chipRadius),
                        border: Border.all(
                          color: _tab == tab ? theme.accent : theme.border,
                        ),
                      ),
                      child: Text(
                        tab.label,
                        style: TextStyle(
                          color: _tab == tab
                              ? theme.accentForeground
                              : theme.textSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  if (tab != _SavedTab.values.last) const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ),
        // Recently viewed strip
        if (recents.isNotEmpty && _tab == _SavedTab.favorites) ...[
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
                        child: WallpaperArtwork(item: item, cacheWidth: 220),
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
          _SavedTab.favorites => favorites.isEmpty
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
                    subtitle:
                        'Bookmark a curated set to keep matching wallpapers together.',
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
                          borderRadius:
                              BorderRadius.circular(state.cornerStyle.cardRadius),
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
                                      child: WallpaperArtwork(
                                        item: item,
                                        cacheWidth: 160,
                                      ),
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
          _SavedTab.collections => collections.isEmpty
              ? SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(
                    icon: Icons.collections_bookmark_outlined,
                    title: 'Create your own collections',
                    subtitle:
                        'Group favorite wallpapers into custom boards like "Work Focus" or "AMOLED Night".',
                    actionLabel: 'New Collection',
                    theme: theme,
                    onAction: () => _promptCreateOrRenameCollection(),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                  sliver: SliverList.separated(
                    itemCount: collections.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final col = collections[index];
                      final items = state.collectionItems(col);
                      return GestureDetector(
                        onTap: () => _openCollectionDetail(col),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: theme.surface,
                            borderRadius:
                                BorderRadius.circular(state.cornerStyle.cardRadius),
                            border: Border.all(color: theme.border),
                          ),
                          child: Row(
                            children: [
                              if (items.isNotEmpty)
                                for (final item in items.take(3))
                                  Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(9),
                                      child: SizedBox(
                                        width: 40,
                                        height: 62,
                                        child: WallpaperArtwork(
                                          item: item,
                                          cacheWidth: 160,
                                        ),
                                      ),
                                    ),
                                  )
                              else
                                Container(
                                  width: 48,
                                  height: 62,
                                  decoration: BoxDecoration(
                                    color: theme.surfaceElevated,
                                    borderRadius: BorderRadius.circular(9),
                                    border: Border.all(color: theme.border),
                                  ),
                                  child: Icon(
                                    Icons.collections_bookmark_outlined,
                                    color: theme.textSecondary,
                                    size: 20,
                                  ),
                                ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      col.name,
                                      style: TextStyle(
                                        color: theme.textPrimary,
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${items.length} wallpaper${items.length == 1 ? '' : 's'}',
                                      style: TextStyle(
                                        color: theme.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: theme.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
          _SavedTab.downloaded => downloaded.isEmpty
              ? SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(
                    icon: Icons.download_done_rounded,
                    title: 'No downloads yet',
                    subtitle:
                        'Wallpapers you export or save from Preview will appear here for quick access.',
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
                        item: downloaded[index],
                        onTap: () => _openPreview(downloaded[index]),
                      ),
                      childCount: downloaded.length,
                    ),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.62,
                    ),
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
                      (context, index) {
                        final item = customs[index];
                        return Stack(
                          children: [
                            WallpaperCard(
                              item: item,
                              onTap: () => _openPreview(item),
                            ),
                            Positioned(
                              top: 10,
                              left: 10,
                              child: GestureDetector(
                                onTap: () async {
                                  await state.removeCustomWallpaper(item.id);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Removed "${item.title}"'),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.black.withValues(alpha: 0.56),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.22),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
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
              style: TextStyle(
                color: theme.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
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
              child: Text(
                actionLabel,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CollectionNameDialog extends StatefulWidget {
  const _CollectionNameDialog({
    required this.title,
    required this.initialValue,
    required this.confirmLabel,
    required this.theme,
  });

  final String title;
  final String initialValue;
  final String confirmLabel;
  final AppDesignTheme theme;

  @override
  State<_CollectionNameDialog> createState() => _CollectionNameDialogState();
}

class _CollectionNameDialogState extends State<_CollectionNameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    return AlertDialog(
      backgroundColor: theme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        widget.title,
        style: TextStyle(
          color: theme.textPrimary,
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 32,
        style: TextStyle(color: theme.textPrimary),
        decoration: InputDecoration(
          hintText: 'e.g. Weekend Minimal, Night OLED...',
          hintStyle: TextStyle(color: theme.textSecondary, fontSize: 13),
          filled: true,
          fillColor: theme.surfaceElevated,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: theme.border),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: theme.textSecondary)),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          style: FilledButton.styleFrom(
            backgroundColor: theme.accent,
            foregroundColor: theme.accentForeground,
          ),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
