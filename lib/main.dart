import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/app_shell.dart';
import 'screens/onboarding_screen.dart';
import 'state/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PrismWallApp());
}

class PrismWallApp extends StatefulWidget {
  const PrismWallApp({
    super.key,
    this.initialState,
    this.skipHydration = false,
  });

  final AppState? initialState;
  final bool skipHydration;

  @override
  State<PrismWallApp> createState() => _PrismWallAppState();
}

class _PrismWallAppState extends State<PrismWallApp> {
  late final AppState _state;
  late final bool _ownsState;
  bool? _lastIsDark;

  @override
  void initState() {
    super.initState();
    if (widget.initialState != null) {
      _state = widget.initialState!;
      _ownsState = false;
    } else {
      _state = AppState();
      _ownsState = true;
    }
    if (!widget.skipHydration) {
      _state.loadFromStorage();
    }
  }

  @override
  void dispose() {
    if (_ownsState) {
      _state.dispose();
    }
    super.dispose();
  }

  void _syncSystemUi(bool isDark) {
    if (_lastIsDark == isDark) return;
    _lastIsDark = isDark;
    SystemChrome.setSystemUIOverlayStyle(
      isDark
          ? SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent)
          : SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _state,
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) {
          final design = _state.designTheme;
          _syncSystemUi(design.isDark);

          return MaterialApp(
            title: 'PrismWall',
            debugShowCheckedModeBanner: false,
            theme: design.toMaterialTheme(_state.cornerStyle),
            builder: (context, child) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  // On actual phones/narrow viewports, fill edge-to-edge cleanly.
                  if (constraints.maxWidth <= 540) {
                    return child ?? const SizedBox.shrink();
                  }
                  // On wide desktop previews, present a sleek centered mobile canvas.
                  return ColoredBox(
                    color: design.outerCanvas,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Container(
                          width: constraints.maxWidth >= 900 ? 440 : 420,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(36),
                            border: Border.all(
                              color: design.isDark
                                  ? Colors.white.withValues(alpha: 0.14)
                                  : Colors.black.withValues(alpha: 0.12),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withValues(alpha: design.isDark ? 0.55 : 0.18),
                                blurRadius: 48,
                                offset: const Offset(0, 20),
                              ),
                            ],
                          ),
                          child: MediaQuery(
                            data: MediaQuery.of(context).copyWith(
                              size: Size(
                                constraints.maxWidth >= 900 ? 440 : 420,
                                constraints.maxHeight - 32,
                              ),
                            ),
                            child: child ?? const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
            home: _state.onboardingCompleted
                ? const AppShell()
                : OnboardingScreen(onComplete: _state.completeOnboarding),
          );
        },
      ),
    );
  }
}
