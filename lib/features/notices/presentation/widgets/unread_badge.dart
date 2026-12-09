import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../formatting/relative_time.dart';

/// A pill next to the title with the number of unread notices. It animates as
/// the count changes and hides at zero.
class UnreadBadge extends StatelessWidget {
  const UnreadBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final locale = context.locale.toString();

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: count == 0
          ? const SizedBox.shrink()
          : Semantics(
              key: ValueKey(count),
              label: context.tr(
                LocaleKeys.notices_unread_badge_semantics,
                args: [formatCount(count, locale)],
              ),
              excludeSemantics: true,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: s.sm,
                  vertical: s.xxs,
                ),
                decoration: BoxDecoration(
                  color: context.colors.primary,
                  borderRadius: BorderRadius.circular(s.radiusLg),
                ),
                child: Text(
                  formatCount(count, locale),
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
    );
  }
}
