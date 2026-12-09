import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_palette.dart';
import 'app_spacing.dart';

/// Builds the light and dark [ThemeData] from the brief's palette.
abstract final class AppTheme {
  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: AppColors.white,
          primaryContainer: AppColors.tint,
          onPrimaryContainer: AppColors.ink,
          surface: AppColors.white,
          onSurface: AppColors.ink,
          onSurfaceVariant: AppColors.mutedInk,
          outline: AppColors.outlineLight,
          outlineVariant: AppColors.outlineLight,
          error: AppColors.danger,
          onError: AppColors.white,
          errorContainer: AppColors.danger.withValues(alpha: 0.12),
          inverseSurface: AppColors.ink,
          onInverseSurface: AppColors.white,
        );

    return _build(
      scheme,
      const AppPalette(
        skeleton: AppColors.skeletonLight,
        mutedText: AppColors.mutedInk,
        iconTileBackground: AppColors.tint,
        unreadAccent: AppColors.primary,
        readOpacity: 0.55,
      ),
    );
  }

  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.primaryDark,
          onPrimary: AppColors.ink,
          primaryContainer: AppColors.tintDark,
          onPrimaryContainer: AppColors.tint,
          surface: AppColors.surfaceDark,
          surfaceContainerLow: AppColors.surfaceDarkRaised,
          onSurface: AppColors.tint,
          onSurfaceVariant: AppColors.mutedInkDark,
          outline: AppColors.outlineDark,
          outlineVariant: AppColors.outlineDark,
          error: AppColors.dangerDark,
          onError: AppColors.ink,
          errorContainer: AppColors.dangerDark.withValues(alpha: 0.18),
          inverseSurface: AppColors.tint,
          onInverseSurface: AppColors.ink,
        );

    return _build(
      scheme,
      const AppPalette(
        skeleton: AppColors.skeletonDark,
        mutedText: AppColors.mutedInkDark,
        iconTileBackground: AppColors.tintDark,
        unreadAccent: AppColors.primaryDark,
        readOpacity: 0.5,
      ),
    );
  }

  static ThemeData _build(ColorScheme scheme, AppPalette palette) {
    const spacing = AppSpacing.regular;
    final isDark = scheme.brightness == Brightness.dark;

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
    );

    final textTheme = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(spacing.radiusMd),
      side: BorderSide(color: scheme.outline),
    );

    return base.copyWith(
      textTheme: textTheme,
      extensions: [spacing, palette],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: isDark ? scheme.surfaceContainerLow : scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: cardShape,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        disabledColor: scheme.surface,
        side: BorderSide(color: scheme.outline),
        shape: const StadiumBorder(),
        showCheckmark: false,
        labelStyle: textTheme.labelLarge?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onPrimary,
        ),
        padding: EdgeInsets.symmetric(horizontal: spacing.xs),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: scheme.primary,
        textColor: scheme.onPrimary,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: const StadiumBorder(),
          padding: EdgeInsets.symmetric(
            horizontal: spacing.xl,
            vertical: spacing.sm,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.white,
        ),
        actionTextColor: AppColors.snackAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radiusSm),
        ),
      ),
      // The default "off" switch was nearly invisible on our light surfaces.
      // A visible outline and thumb make the off state readable.
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.onSurfaceVariant,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surface,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : scheme.onSurfaceVariant,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      dividerTheme: DividerThemeData(color: scheme.outline, space: 1),
    );
  }
}
