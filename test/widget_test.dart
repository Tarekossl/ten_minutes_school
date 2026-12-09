import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ten_minutes_school/core/theme/app_palette.dart';
import 'package:ten_minutes_school/core/theme/app_spacing.dart';
import 'package:ten_minutes_school/core/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('light and dark themes expose the spacing and palette tokens', () {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        expect(theme.extension<AppSpacing>(), isNotNull);
        expect(theme.extension<AppPalette>(), isNotNull);
      }
    });

    test('light theme uses the brief primary colour', () {
      expect(AppTheme.light().colorScheme.primary, const Color(0xFF0891B2));
      expect(AppTheme.dark().brightness, Brightness.dark);
    });
  });
}
