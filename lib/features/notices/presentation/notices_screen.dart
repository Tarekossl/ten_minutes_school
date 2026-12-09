import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/locale_keys.g.dart';
import '../../../core/theme/theme_context.dart';

/// The single screen of the app.
///
/// This is the Step 1 shell. It only shows the app bar and filter chips, so the
/// theme and both languages can be checked. Step 4 adds the list and its states.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.spacing;

    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.notices_title.tr()),
        actions: [
          TextButton(
            onPressed: null,
            child: Text(LocaleKeys.notices_mark_all_read.tr()),
          ),
          SizedBox(width: s.sm),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: s.lg),
        child: Wrap(
          spacing: s.sm,
          runSpacing: s.sm,
          children: [
            ChoiceChip(
              label: Text(LocaleKeys.filters_all.tr()),
              selected: true,
              onSelected: (_) {},
            ),
            ChoiceChip(
              label: Text(LocaleKeys.filters_unread.tr()),
              selected: false,
              onSelected: (_) {},
            ),
          ],
        ),
      ),
    );
  }
}
