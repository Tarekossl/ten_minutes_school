import 'package:material_ui/material_ui.dart';

/// Raw brand palette from the design brief.
///
/// Widgets must not use these directly: they read colours from
/// `Theme.of(context).colorScheme` or [AppPalette] instead. Only the theme
/// builder in `app_theme.dart` touches this class.
abstract final class AppColors {
  // Brief palette.
  static const Color primary = Color(0xFF0891B2);
  static const Color tint = Color(0xFFE6F6FA);
  static const Color ink = Color(0xFF0F2530);
  static const Color danger = Color(0xFFE5484D);

  // Supporting neutrals derived from the palette.
  static const Color white = Color(0xFFFFFFFF);
  static const Color mutedInk = Color(0xFF5B6B73);
  static const Color outlineLight = Color(0xFFD9E2E7);
  static const Color skeletonLight = Color(0xFFE2E8EE);

  // Dark mode counterparts.
  static const Color primaryDark = Color(0xFF38BDD8);
  static const Color surfaceDark = Color(0xFF0F2530);
  static const Color surfaceDarkRaised = Color(0xFF16323F);
  static const Color tintDark = Color(0xFF12404D);
  static const Color mutedInkDark = Color(0xFF9FB3BC);
  static const Color outlineDark = Color(0xFF24495A);
  static const Color skeletonDark = Color(0xFF1D3B48);
  static const Color dangerDark = Color(0xFFFF6B6F);

  // Snackbar action on the dark snackbar surface.
  static const Color snackAction = Color(0xFF67E8F9);
}
