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
              LocaleKeys.settings_title.tr(),
              style: context.text.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            heading(LocaleKeys.settings_language.tr()),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: AppLocales.english.languageCode,
                  label: Text(LocaleKeys.settings_english.tr()),
                ),
                ButtonSegment(
                  value: AppLocales.bangla.languageCode,
                  label: Text(LocaleKeys.settings_bangla.tr()),
                ),
              ],
              selected: {context.locale.languageCode},
              onSelectionChanged: (value) => context.setLocale(
                value.first == AppLocales.bangla.languageCode
                    ? AppLocales.bangla
                    : AppLocales.english,
              ),
            ),
            heading(LocaleKeys.settings_theme.tr()),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(LocaleKeys.settings_theme_system.tr()),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(LocaleKeys.settings_theme_light.tr()),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(LocaleKeys.settings_theme_dark.tr()),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (value) => ref
                  .read(themeModeControllerProvider.notifier)
                  .set(value.first),
            ),
            heading(LocaleKeys.debug_title.tr()),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(LocaleKeys.debug_fail_next_load.tr()),
              value: debug.failNextLoad,
              onChanged: debugCtrl.setFailNextLoad,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(LocaleKeys.debug_fail_next_save.tr()),
              value: debug.failNextSave,
              onChanged: debugCtrl.setFailNextSave,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(LocaleKeys.debug_empty_response.tr()),
              value: debug.emptyResponse,
              onChanged: debugCtrl.setEmptyResponse,
            ),
            SizedBox(height: s.sm),
            OutlinedButton.icon(
              icon: const Icon(Icons.refresh),
              label: Text(LocaleKeys.debug_reload.tr()),
              onPressed: () {
                Navigator.of(context).pop();
                ref.read(noticesControllerProvider.notifier).retry();
              },
            ),
          ],
        ),
      ),
    );
  }
}
