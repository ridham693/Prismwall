import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onComplete,
  });

  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const _pages = [
    (
      icon: Icons.layers_rounded,
      accent: Color(0xFF38BDF8),
      badge: '2,134+ WALLPAPERS',
      title: 'Curated art, anime vibes & live 3D scenes',
      body:
          'Explore photography, minimalist gradients, true AMOLED beams, original anime-inspired worlds, and 24 interactive perspective 3D wallpapers — all crisp and offline-ready.',
    ),
    (
      icon: Icons.auto_fix_high_rounded,
      accent: Color(0xFFD68C5C),
      badge: 'DESIGN STUDIO & PHOTO EDITOR',
      title: 'Frame, grade, and preview every front clock',
      body:
          'Edit your own gallery photos with Undo/Redo, 10 film filters, frames, and captions. Preview 8 lock-screen clock styles, 5 font families, live time, and paired blur home screens.',
    ),
    (
      icon: Icons.schedule_rounded,
      accent: Color(0xFF34D399),
      badge: 'NATIVE ANDROID + WEB STUDIO',
      title: 'Honest, reliable wallpaper controls',
      body:
          'On Android, apply directly to Home & Lock Screen, share via the system sheet, and schedule real hourly/daily auto-rotation. On Web and iOS, export full-resolution PNGs to save or set anytime.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppStateScope.of(context).designTheme;
    final active = _pages[_page];

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    'PrismWall',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: widget.onComplete,
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        color: theme.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (idx) => setState(() => _page = idx),
                  itemBuilder: (context, idx) {
                    final p = _pages[idx];
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 118,
                              height: 118,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    p.accent.withValues(alpha: 0.32),
                                    p.accent.withValues(alpha: 0.04),
                                  ],
                                ),
                                border: Border.all(
                                  color: p.accent.withValues(alpha: 0.45),
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(p.icon, size: 48, color: p.accent),
                            ),
                            const SizedBox(height: 28),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: p.accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: p.accent.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Text(
                                p.badge,
                                style: TextStyle(
                                  color: p.accent,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              p.title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: theme.textPrimary,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.7,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              p.body,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: theme.textSecondary,
                                fontSize: 14.5,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _page == i ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _page == i ? active.accent : theme.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _next,
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.accent,
                      foregroundColor: theme.accentForeground,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      _page == _pages.length - 1 ? 'Start Exploring' : 'Continue',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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
