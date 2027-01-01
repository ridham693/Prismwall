import 'package:material_ui/material_ui.dart';

import '../models/wallpaper_item.dart';
import '../state/app_state.dart';
import '../theme/app_design_theme.dart';
import 'wallpaper_artwork.dart';

class WallpaperCard extends StatelessWidget {
  const WallpaperCard({
    super.key,
    required this.item,
    required this.onTap,
    this.compact = false,
    this.editorial = false,
    this.heroTag,
  });

  final WallpaperItem item;
  final VoidCallback onTap;
  final bool compact;
  final bool editorial;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;
    final radius = BorderRadius.circular(
      compact ? (state.cornerStyle.cardRadius * 0.75).clamp(6, 18) : state.cornerStyle.cardRadius,
    );
    final isFav = state.isFavorite(item.id);
    final isActive = state.activeWallpaperId == item.id;
    final thumbCacheWidth = editorial ? 900 : (compact ? 260 : 520);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: isActive ? theme.accent.withValues(alpha: 0.85) : theme.border,
            width: isActive ? 1.5 : 1,
          ),
          boxShadow: theme.isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: AspectRatio(
            aspectRatio: editorial
                ? 0.92
                : (compact ? 0.62 : item.aspectRatio),
            child: Stack(
              fit: StackFit.expand,
              children: [
                heroTag != null
                    ? Hero(
                        tag: heroTag!,
                        child: WallpaperArtwork(
                          item: item,
                          cacheWidth: thumbCacheWidth,
                        ),
                      )
                    : WallpaperArtwork(
                        item: item,
                        cacheWidth: thumbCacheWidth,
                      ),
                // Soft bottom scrim for crisp text legibility
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.48, 1.0],
                      colors: [
                        Colors.transparent,
                        Color(0xC20B0C0E),
                      ],
                    ),
                  ),
                ),
                if ((isActive || item.is3D) && !compact)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: _TinyPill(
                      label: isActive ? 'Active' : '3D',
                      background: isActive
                          ? theme.accent
                          : Colors.black.withValues(alpha: 0.52),
                      foreground: isActive ? theme.accentForeground : Colors.white,
                    ),
                  ),
                if (!compact)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _FavoriteButton(
                      isFavorite: isFav,
                      onTap: () => state.toggleFavorite(item.id),
                    ),
                  ),
                Positioned(
                  left: compact ? 8 : 12,
                  right: compact ? 8 : 12,
                  bottom: compact ? 8 : 12,
                  child: editorial
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    item.category.label.toUpperCase(),
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.72),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    item.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.4,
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
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (final c in item.palette.take(3))
                                  Container(
                                    width: 14,
                                    height: 14,
                                    margin: const EdgeInsets.only(left: 4),
                                    decoration: BoxDecoration(
                                      color: c,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.45),
                                        width: 1,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: compact ? 11 : 14,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.2,
                              ),
                            ),
                            if (!compact) ...[
                              const SizedBox(height: 2),
                              Text(
                                item.category.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.72),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({
    required this.isFavorite,
    required this.onTap,
  });

  final bool isFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: 0.48),
          border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
        ),
        child: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: 16,
          color: isFavorite ? const Color(0xFFFF7A6B) : Colors.white,
        ),
      ),
    );
  }
}

class _TinyPill extends StatelessWidget {
  const _TinyPill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
