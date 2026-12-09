import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';
import 'app_spacing.dart';

/// Short accessors for theme tokens.
extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
