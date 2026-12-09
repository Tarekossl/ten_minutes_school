import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/debug/debug_switches.dart';
import '../../../../core/l10n/app_locales.dart';
import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/settings/theme_mode_controller.dart';
import '../../../../core/theme/theme_context.dart';
import '../providers/notices_controller.dart';

/// A bottom sheet with language, theme and the debug switches used to show
/// the error, empty and rollback states.
class SettingsSheet extends ConsumerWidget {
  const SettingsSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const SettingsSheet(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.spacing;
    final themeMode = ref.watch(themeModeControllerProvider);
    final debug = ref.watch(debugSwitchesControllerProvider);
    final debugCtrl = ref.read(debugSwitchesControllerProvider.notifier);

    Widget heading(String text) => Padding(
      padding: EdgeInsets.only(top: s.lg, bottom: s.sm),
      child: Text(
        text,
        style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(s.lg, 0, s.lg, s.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr(LocaleKeys.settings_title),
              style: context.text.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            heading(context.tr(LocaleKeys.settings_language)),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: AppLocales.english.languageCode,
                  label: Text(context.tr(LocaleKeys.settings_english)),
                ),
                ButtonSegment(
                  value: AppLocales.bangla.languageCode,
                  label: Text(context.tr(LocaleKeys.settings_bangla)),
                ),
              ],
              selected: {context.locale.languageCode},
              onSelectionChanged: (value) => context.setLocale(
                value.first == AppLocales.bangla.languageCode
                    ? AppLocales.bangla
                    : AppLocales.english,
              ),
            ),
            heading(context.tr(LocaleKeys.settings_theme)),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(context.tr(LocaleKeys.settings_theme_system)),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(context.tr(LocaleKeys.settings_theme_light)),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(context.tr(LocaleKeys.settings_theme_dark)),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (value) => ref
                  .read(themeModeControllerProvider.notifier)
                  .set(value.first),
            ),
            heading(context.tr(LocaleKeys.debug_title)),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr(LocaleKeys.debug_fail_next_load)),
              value: debug.failNextLoad,
              onChanged: debugCtrl.setFailNextLoad,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr(LocaleKeys.debug_fail_next_save)),
              value: debug.failNextSave,
              onChanged: debugCtrl.setFailNextSave,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr(LocaleKeys.debug_empty_response)),
              value: debug.emptyResponse,
              onChanged: debugCtrl.setEmptyResponse,
            ),
            SizedBox(height: s.sm),
            OutlinedButton.icon(
              icon: const Icon(Icons.refresh),
              label: Text(context.tr(LocaleKeys.debug_reload)),
              onPressed: () {
                // Read the controller before closing the sheet: once the
                // sheet is popped, its `ref` must not be used any more.
                final controller = ref.read(noticesControllerProvider.notifier);
                Navigator.of(context).pop();
                controller.retry();
              },
            ),
          ],
        ),
      ),
    );
  }
}
