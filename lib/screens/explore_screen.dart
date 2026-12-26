import 'package:material_ui/material_ui.dart';

import '../models/wallpaper_item.dart';
import '../services/gallery_picker_service.dart';
import '../state/app_state.dart';
import '../theme/app_design_theme.dart';
import '../widgets/wallpaper_artwork.dart';
import '../widgets/wallpaper_card.dart';
import 'wallpaper_preview_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.onOpenThemePicker,
  });

  final VoidCallback onOpenThemePicker;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final PageController _heroController = PageController(viewportFraction: 0.90);
  final TextEditingController _searchController = TextEditingController();
  int _heroIndex = 0;
  bool _searchOpen = false;

  @override
  void dispose() {
    _heroController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openPreview(WallpaperItem item, {Object? heroTag}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WallpaperPreviewScreen(item: item, heroTag: heroTag),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;
    final items = state.filteredWallpapers;
    final featured = state.featuredWallpapers;

    return CustomScrollView(
      slivers: [
        // Header bar
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PrismWall',
                          style: TextStyle(
                            color: theme.textPrimary,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.9,
                            height: 1.05,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${theme.name} theme · ${state.allWallpapers.length} designs',
                          style: TextStyle(
                            color: theme.textSecondary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _HeaderActionButton(
                    icon: Icons.add_photo_alternate_outlined,
                    tooltip: 'Add photo from gallery',
                    theme: theme,
                    onTap: () => GalleryPickerService.pickAndEdit(context),
                  ),
                  const SizedBox(width: 8),
                  _HeaderActionButton(
                    icon: _searchOpen ? Icons.close_rounded : Icons.search_rounded,
                    tooltip: 'Search wallpapers',
                    theme: theme,
                    onTap: () {
                      setState(() {
                        _searchOpen = !_searchOpen;
                        if (!_searchOpen) {
                          _searchController.clear();
                          state.setSearchQuery('');
                        }
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  _HeaderActionButton(
                    icon: Icons.contrast_rounded,
                    tooltip: 'Switch app style',
                    theme: theme,
                    accentDot: true,
                    onTap: widget.onOpenThemePicker,
                  ),
                ],
              ),
            ),
          ),
        ),
        // Expandable search bar
        if (_searchOpen)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: state.setSearchQuery,
                style: TextStyle(color: theme.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Search anime, dunes, prism, minimalist...',
                  hintStyle: TextStyle(color: theme.textSecondary, fontSize: 13.5),
                  prefixIcon: Icon(Icons.search_rounded, color: theme.textSecondary, size: 20),
                  filled: true,
                  fillColor: theme.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(state.cornerStyle.chipRadius),
                    borderSide: BorderSide(color: theme.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(state.cornerStyle.chipRadius),
                    borderSide: BorderSide(color: theme.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(state.cornerStyle.chipRadius),
                    borderSide: BorderSide(color: theme.accent),
                  ),
                ),
              ),
            ),
          ),
        // Featured editorial carousel (shown when browsing unfiltered)
        if (!_searchOpen &&
            state.selectedCategory == WallpaperCategory.all &&
            state.selectedTone == null) ...[
          SliverToBoxAdapter(
            child: SizedBox(
              height: 248,
              child: PageView.builder(
                controller: _heroController,
                itemCount: featured.length,
                onPageChanged: (idx) => setState(() => _heroIndex = idx),
                itemBuilder: (context, index) {
                  final item = featured[index];
                  final radius = BorderRadius.circular(state.cornerStyle.cardRadius + 4);
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: GestureDetector(
                      onTap: () => _openPreview(item),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: radius,
                          border: Border.all(color: theme.border),
                        ),
                        child: ClipRRect(
                          borderRadius: radius,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              WallpaperArtwork(item: item),
                              const DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    stops: [0.3, 1.0],
                                    colors: [Colors.transparent, Color(0xD6090B0E)],
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 18,
                                right: 18,
                                bottom: 18,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'FEATURED · ${item.category.label.toUpperCase()}',
                                            style: TextStyle(
                                              color: theme.accent,
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 1.1,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            item.title,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 22,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: -0.5,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.subtitle,
                                            style: TextStyle(
                                              color: Colors.white.withValues(alpha: 0.78),
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Text(
                                        'Preview',
                                        style: TextStyle(
                                          color: Color(0xFF141518),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < featured.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: _heroIndex == i ? 20 : 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: _heroIndex == i ? theme.accent : theme.border,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
        // Style category chips
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Row(
              children: [
                for (var index = 0; index < WallpaperCategory.values.length; index++) ...[
                  Builder(
                    builder: (context) {
                      final category = WallpaperCategory.values[index];
                      final selected = state.selectedCategory == category;
                      return GestureDetector(
                        key: Key('cat_${category.name}'),
                        onTap: () => state.setCategory(category),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected ? theme.accent : theme.surface,
                            borderRadius: BorderRadius.circular(state.cornerStyle.chipRadius),
                            border: Border.all(
                              color: selected ? theme.accent : theme.border,
                            ),
                          ),
                          child: Text(
                            category.label,
                            style: TextStyle(
                              color: selected ? theme.accentForeground : theme.textPrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  if (index < WallpaperCategory.values.length - 1) const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ),
        // Tone swatches & grid density switch
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            child: Row(
              children: [
                Text(
                  'Tone',
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 10),
                for (final tone in ColorTone.values) ...[
                  GestureDetector(
                    onTap: () => state.toggleTone(tone),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 22,
                      height: 22,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: tone.swatchColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: state.selectedTone == tone
                              ? theme.accent
                              : theme.border,
                          width: state.selectedTone == tone ? 2.5 : 1,
                        ),
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    final all = GridDensity.values;
                    final next = all[(all.indexOf(state.gridDensity) + 1) % all.length];
                    state.setGridDensity(next);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: theme.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: theme.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          switch (state.gridDensity) {
                            GridDensity.gallery => Icons.grid_view_rounded,
                            GridDensity.compact => Icons.apps_rounded,
                            GridDensity.editorial => Icons.view_agenda_outlined,
                          },
                          size: 14,
                          color: theme.textPrimary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          state.gridDensity.label,
                          style: TextStyle(
                            color: theme.textPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Wallpaper grid
        if (items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.filter_list_off_rounded, size: 36, color: theme.textSecondary),
                    const SizedBox(height: 12),
                    Text(
                      'No matching wallpapers',
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Try clearing your search or tone filter.',
                      style: TextStyle(color: theme.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () {
                        _searchController.clear();
                        state.clearFilters();
                      },
                      child: Text(
                        'Reset Filters',
                        style: TextStyle(color: theme.accent, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else if (state.gridDensity == GridDensity.gallery)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            sliver: SliverToBoxAdapter(
              child: _MasonryTwoColumn(
                items: items.take(state.visibleLimit).toList(growable: false),
                onTap: (item) => _openPreview(item, heroTag: 'explore_${item.id}'),
              ),
            ),
          )
        else if (state.gridDensity == GridDensity.compact)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) => WallpaperCard(
                  item: items[index],
                  compact: true,
                  heroTag: 'explore_${items[index].id}',
                  onTap: () => _openPreview(
                    items[index],
                    heroTag: 'explore_${items[index].id}',
                  ),
                ),
                childCount: items.length > state.visibleLimit
                    ? state.visibleLimit
                    : items.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.62,
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            sliver: SliverList.separated(
              itemCount: items.length > state.visibleLimit
                  ? state.visibleLimit
                  : items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, index) => WallpaperCard(
                item: items[index],
                editorial: true,
                heroTag: 'explore_${items[index].id}',
                onTap: () => _openPreview(
                  items[index],
                  heroTag: 'explore_${items[index].id}',
                ),
              ),
            ),
          ),
        // Pagination footer for browsing all 1,092+ wallpapers smoothly
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 112),
            child: items.length > state.visibleLimit
                ? Center(
                    child: OutlinedButton.icon(
                      onPressed: () => state.loadMore(step: 48),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.textPrimary,
                        side: BorderSide(color: theme.border),
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      icon: Icon(Icons.expand_more_rounded, color: theme.accent, size: 19),
                      label: Text(
                        'Load more (${items.length - state.visibleLimit} left)',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}

class _MasonryTwoColumn extends StatelessWidget {
  const _MasonryTwoColumn({
    required this.items,
    required this.onTap,
  });

  final List<WallpaperItem> items;
  final ValueChanged<WallpaperItem> onTap;

  @override
  Widget build(BuildContext context) {
    final left = <WallpaperItem>[];
    final right = <WallpaperItem>[];
    for (var i = 0; i < items.length; i++) {
      if (i.isEven) {
        left.add(items[i]);
      } else {
        right.add(items[i]);
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              for (var i = 0; i < left.length; i++) ...[
                WallpaperCard(
                  item: left[i],
                  heroTag: 'explore_${left[i].id}',
                  onTap: () => onTap(left[i]),
                ),
                if (i < left.length - 1) const SizedBox(height: 12),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              const SizedBox(height: 18),
              for (var i = 0; i < right.length; i++) ...[
                WallpaperCard(
                  item: right[i],
                  heroTag: 'explore_${right[i].id}',
                  onTap: () => onTap(right[i]),
                ),
                if (i < right.length - 1) const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  const _HeaderActionButton({
    required this.icon,
    required this.tooltip,
    required this.theme,
    required this.onTap,
    this.accentDot = false,
  });

  final IconData icon;
  final String tooltip;
  final AppDesignTheme theme;
  final VoidCallback onTap;
  final bool accentDot;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: theme.surface,
            shape: BoxShape.circle,
            border: Border.all(color: theme.border),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 19, color: theme.textPrimary),
              if (accentDot)
                Positioned(
                  right: 9,
                  top: 9,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: theme.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
