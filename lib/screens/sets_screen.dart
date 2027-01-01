import 'package:material_ui/material_ui.dart';

import '../data/wallpaper_catalog.dart';
import '../models/wallpaper_item.dart';
import '../services/wallpaper_platform_service.dart';
import '../state/app_state.dart';
import '../theme/app_design_theme.dart';
import '../widgets/wallpaper_artwork.dart';
import 'wallpaper_preview_screen.dart';

class SetsScreen extends StatelessWidget {
  const SetsScreen({super.key});

  void _openSetDetail(BuildContext context, WallpaperSet set) {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;
    final items = WallpaperCatalog.itemsForSet(set);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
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
                const SizedBox(height: 18),
                Text(
                  set.category.label.toUpperCase(),
                  style: TextStyle(
                    color: set.accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  set.title,
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  set.description,
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 220,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: items.length > 8 ? 8 : items.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) => GestureDetector(
                      onTap: () {
                        Navigator.of(ctx).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => WallpaperPreviewScreen(item: items[i]),
                          ),
                        );
                      },
                      child: SizedBox(
                        width: 112,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            state.cornerStyle.cardRadius * 0.8,
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              WallpaperArtwork(item: items[i], cacheWidth: 360),
                              const DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    stops: [0.55, 1],
                                    colors: [
                                      Colors.transparent,
                                      Color(0xBD0A0B0E),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 8,
                                right: 8,
                                bottom: 8,
                                child: Text(
                                  items[i].title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await state.setRotationSet(set.id);
                          final result =
                              state.rotationFrequency == RotationFrequency.off
                                  ? await state
                                      .setRotationFrequency(RotationFrequency.daily)
                                  : await state.syncAutoRotateSchedule();
                          if (!ctx.mounted) return;
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(result.message)),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.textPrimary,
                          side: BorderSide(color: theme.border),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        icon: const Icon(Icons.autorenew_rounded, size: 18),
                        label: const Text(
                          'Auto-Rotate',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          state.saveAllFromSet(set);
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Saved all ${items.length} walls from "${set.title}"',
                              ),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: theme.accent,
                          foregroundColor: theme.accentForeground,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                        label: const Text(
                          'Save Set',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;
    final activeRotationSet = WallpaperCatalog.sets.firstWhere(
      (s) => s.id == state.rotationSetId,
      orElse: () => WallpaperCatalog.sets.first,
    );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Style Sets',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.9,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Coordinated packs built for matching lock & home aesthetics',
                    style: TextStyle(color: theme.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Auto-rotate schedule card backed by Android JobScheduler
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.surface,
                borderRadius: BorderRadius.circular(state.cornerStyle.cardRadius),
                border: Border.all(color: theme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: theme.accent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          Icons.autorenew_rounded,
                          color: theme.accent,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Auto-Rotate Schedule',
                              style: TextStyle(
                                color: theme.textPrimary,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Active pack: ${activeRotationSet.title}',
                              style: TextStyle(
                                color: theme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final res = await state.rotateNow();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(res.message)),
                          );
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: theme.accent,
                          visualDensity: VisualDensity.compact,
                        ),
                        icon: const Icon(Icons.skip_next_rounded, size: 17),
                        label: const Text(
                          'Rotate',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final freq in RotationFrequency.values) ...[
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final res = await state.setRotationFrequency(freq);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(res.message)),
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: state.rotationFrequency == freq
                                    ? theme.accent
                                    : theme.surfaceElevated,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                freq.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: state.rotationFrequency == freq
                                      ? theme.accentForeground
                                      : theme.textSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (freq != RotationFrequency.values.last)
                          const SizedBox(width: 6),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Target:',
                        style: TextStyle(
                          color: theme.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      for (final target in WallpaperTarget.values)
                        GestureDetector(
                          onTap: () => state.setRotationTarget(target),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: state.rotationTarget == target
                                  ? theme.accentSoft
                                  : theme.surfaceElevated,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: state.rotationTarget == target
                                    ? theme.accent
                                    : theme.border,
                              ),
                            ),
                            child: Text(
                              target.label,
                              style: TextStyle(
                                color: state.rotationTarget == target
                                    ? theme.accent
                                    : theme.textSecondary,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (!WallpaperPlatformService.isAndroid) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Scheduled background rotation uses Android JobScheduler and runs natively in the Android APK. On iOS/Web, rotation preferences are saved for preview only.',
                      style: TextStyle(
                        color: theme.textTertiary,
                        fontSize: 11,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        // Curated sets list
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
          sliver: SliverList.separated(
            itemCount: WallpaperCatalog.sets.length,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final set = WallpaperCatalog.sets[index];
              final items = WallpaperCatalog.itemsForSet(set);
              final isSaved = state.isSetSaved(set.id);
              final isRotating = state.rotationSetId == set.id &&
                  state.rotationFrequency != RotationFrequency.off;
              return _SetCard(
                set: set,
                items: items,
                isSaved: isSaved,
                isRotating: isRotating,
                theme: theme,
                cornerRadius: state.cornerStyle.cardRadius,
                onTap: () => _openSetDetail(context, set),
                onToggleSave: () => state.toggleSavedSet(set.id),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SetCard extends StatelessWidget {
  const _SetCard({
    required this.set,
    required this.items,
    required this.isSaved,
    required this.isRotating,
    required this.theme,
    required this.cornerRadius,
    required this.onTap,
    required this.onToggleSave,
  });

  final WallpaperSet set;
  final List<WallpaperItem> items;
  final bool isSaved;
  final bool isRotating;
  final AppDesignTheme theme;
  final double cornerRadius;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.surface,
          borderRadius: BorderRadius.circular(cornerRadius),
          border: Border.all(
            color: isRotating ? theme.accent.withValues(alpha: 0.7) : theme.border,
          ),
        ),
        child: Row(
          children: [
            // Fanned 3-card preview stack
            SizedBox(
              width: 112,
              height: 120,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  if (items.length > 2)
                    Positioned(
                      left: 44,
                      top: 10,
                      bottom: 10,
                      child: Transform.rotate(
                        angle: 0.12,
                        child: _MiniStackTile(item: items[2], width: 62),
                      ),
                    ),
                  if (items.length > 1)
                    Positioned(
                      left: 22,
                      top: 6,
                      bottom: 6,
                      child: Transform.rotate(
                        angle: 0.05,
                        child: _MiniStackTile(item: items[1], width: 66),
                      ),
                    ),
                  if (items.isNotEmpty)
                    Positioned(
                      left: 0,
                      top: 2,
                      bottom: 2,
                      child: _MiniStackTile(item: items[0], width: 70),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: set.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${items.length} WALLS${isRotating ? ' · ROTATING' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isRotating ? theme.accent : theme.textSecondary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.9,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: onToggleSave,
                        child: Icon(
                          isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 20,
                          color: isSaved ? theme.accent : theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    set.title,
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    set.tagline,
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (final item in items.take(3))
                        Container(
                          width: 14,
                          height: 14,
                          margin: const EdgeInsets.only(right: 5),
                          decoration: BoxDecoration(
                            color: item.palette.length > 1
                                ? item.palette[1]
                                : item.palette[0],
                            shape: BoxShape.circle,
                            border: Border.all(color: theme.border),
                          ),
                        ),
                      const Spacer(),
                      Text(
                        'Open Set',
                        style: TextStyle(
                          color: theme.accent,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: theme.accent,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStackTile extends StatelessWidget {
  const _MiniStackTile({
    required this.item,
    required this.width,
  });

  final WallpaperItem item;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: WallpaperArtwork(item: item, cacheWidth: 220),
      ),
    );
  }
}
