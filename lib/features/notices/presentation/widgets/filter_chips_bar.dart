import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme_context.dart';
import '../../domain/entities/notice_filter.dart';
import '../formatting/notice_labels.dart';
import '../providers/notices_view_providers.dart';

/// All / Unread / Exams / Classes / General. Only one is selected at a time.
class FilterChipsBar extends ConsumerWidget {
  const FilterChipsBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.spacing;
    final selected = ref.watch(selectedFilterProvider);

    return Padding(
      padding: EdgeInsets.fromLTRB(s.lg, s.xs, s.lg, s.md),
      child: Wrap(
        spacing: s.sm,
        runSpacing: s.sm,
        children: [
          for (final filter in NoticeFilter.values)
            ChoiceChip(
              label: Text(
                filter.label(context),
                style: TextStyle(
                  color: filter == selected
                      ? context.colors.onPrimary
                      : context.colors.onSurface,
                ),
              ),
              selected: filter == selected,
              onSelected: (_) =>
                  ref.read(selectedFilterProvider.notifier).select(filter),
            ),
        ],
      ),
    );
  }
}
