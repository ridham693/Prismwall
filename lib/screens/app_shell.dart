import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/app_design_theme.dart';
import '../widgets/floating_nav_bar.dart';
import 'explore_screen.dart';
import 'saved_screen.dart';
import 'sets_screen.dart';
import 'studio_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _openThemePicker() {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;

    showModalBottomSheet<void>(
      context: context,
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
                  'Choose App Style',
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Transforms surface tones, accents, and corner geometry live',
                  style: TextStyle(color: theme.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 16),
                for (final candidate in AppDesignTheme.all) ...[
                  GestureDetector(
                    onTap: () {
                      state.setDesignTheme(candidate.id, adoptDefaultCorners: true);
                      Navigator.of(ctx).pop();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: candidate.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: candidate.id == state.designId
                              ? candidate.accent
                              : theme.border,
                          width: candidate.id == state.designId ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          for (final c in candidate.swatch)
                            Container(
                              width: 18,
                              height: 18,
                              margin: const EdgeInsets.only(right: 5),
                              decoration: BoxDecoration(
                                color: c,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: candidate.isDark
                                      ? Colors.white.withValues(alpha: 0.25)
                                      : Colors.black.withValues(alpha: 0.14),
                                ),
                              ),
                            ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  candidate.name,
                                  style: TextStyle(
                                    color: candidate.textPrimary,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  candidate.tagline,
                                  style: TextStyle(
                                    color: candidate.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (candidate.id == state.designId)
                            Icon(Icons.check_circle_rounded, color: candidate.accent, size: 20),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppStateScope.of(context).designTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: Stack(
        children: [
          IndexedStack(
            index: _index,
            children: [
              TickerMode(
                enabled: _index == 0,
                child: ExploreScreen(onOpenThemePicker: _openThemePicker),
              ),
              TickerMode(
                enabled: _index == 1,
                child: const SetsScreen(),
              ),
              TickerMode(
                enabled: _index == 2,
                child: const StudioScreen(),
              ),
              TickerMode(
                enabled: _index == 3,
                child: SavedScreen(
                  onJumpToExplore: () => setState(() => _index = 0),
                  onJumpToStudio: () => setState(() => _index = 2),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: FloatingNavBar(
              currentIndex: _index,
              onSelected: (i) => setState(() => _index = i),
            ),
          ),
        ],
      ),
    );
  }
}
