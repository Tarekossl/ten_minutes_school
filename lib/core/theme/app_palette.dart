import 'package:material_ui/material_ui.dart';

/// App-specific colours that `ColorScheme` has no slot for.
///
/// Usage: `context.palette.skeleton`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.skeleton,
    required this.mutedText,
    required this.iconTileBackground,
    required this.unreadAccent,
    required this.readOpacity,
  });

  /// Fill colour of skeleton placeholder bars.
  final Color skeleton;

  /// Secondary text, such as "2 h ago · Exams".
  final Color mutedText;

  /// Background of the small rounded icon tile on each notice card.
  final Color iconTileBackground;

  /// Accent used for the unread bar and the "New" label.
  final Color unreadAccent;

  /// Opacity that read notices fade back to.
  final double readOpacity;

  @override
  AppPalette copyWith({
    Color? skeleton,
    Color? mutedText,
    Color? iconTileBackground,
    Color? unreadAccent,
    double? readOpacity,
  }) {
    return AppPalette(
      skeleton: skeleton ?? this.skeleton,
      mutedText: mutedText ?? this.mutedText,
      iconTileBackground: iconTileBackground ?? this.iconTileBackground,
      unreadAccent: unreadAccent ?? this.unreadAccent,
      readOpacity: readOpacity ?? this.readOpacity,
    );
  }

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      iconTileBackground: Color.lerp(
        iconTileBackground,
        other.iconTileBackground,
        t,
      )!,
      unreadAccent: Color.lerp(unreadAccent, other.unreadAccent, t)!,
      readOpacity: readOpacity + (other.readOpacity - readOpacity) * t,
    );
  }
}
