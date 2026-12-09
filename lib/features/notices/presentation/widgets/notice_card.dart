import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/entities/notice.dart';
import '../formatting/notice_labels.dart';
import '../formatting/relative_time.dart';

/// One notice. Tapping opens it in place; swiping flips read or unread.
///
/// Unread does not depend on colour alone. An unread card has:
/// - a bold title,
/// - a "New" text label,
/// - an accent bar on the left edge,
/// - full opacity (read cards fade back),
/// - a screen-reader label "Unread notice".
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.now,
    required this.expanded,
    required this.onTap,
    required this.onSwipe,
  });

  final Notice notice;

  /// The server's clock, used for "2 h ago".
  final DateTime now;
  final bool expanded;
  final VoidCallback onTap;
  final VoidCallback onSwipe;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final palette = context.palette;
    final unread = notice.isUnread;
    final lang = context.locale.languageCode;

    final time = formatRelativeTime(
      context,
      relativeTimeOf(notice.publishedAt, now),
    );

    final card = Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: unread ? palette.unreadAccent : Colors.transparent,
                width: s.xs,
              ),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(s.md, s.md, s.md, s.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CategoryTile(notice: notice),
                SizedBox(width: s.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notice.titleFor(lang),
                        style: context.text.titleSmall?.copyWith(
                          fontWeight: unread
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: s.xxs),
                      Text(
                        '$time · ${notice.category.label(context)}',
                        style: context.text.bodySmall?.copyWith(
                          color: palette.mutedText,
                        ),
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topCenter,
                        child: expanded
                            ? _ExpandedBody(notice: notice, lang: lang)
                            : const SizedBox(width: double.infinity),
                      ),
                    ],
                  ),
                ),
                if (unread) ...[
                  SizedBox(width: s.sm),
                  Text(
                    context.tr(LocaleKeys.notices_new_label),
                    style: context.text.labelLarge?.copyWith(
                      color: palette.unreadAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      button: true,
      expanded: expanded,
      label: unread
          ? context.tr(LocaleKeys.notices_unread_semantics)
          : context.tr(LocaleKeys.notices_read_semantics),
      hint: expanded
          ? context.tr(LocaleKeys.notices_collapse_hint)
          : context.tr(LocaleKeys.notices_expand_hint),
      child: Dismissible(
        key: ValueKey('swipe-${notice.id}'),
        // The card is never removed: a swipe only flips its read state.
        confirmDismiss: (_) async {
          onSwipe();
          return false;
        },
        background: _SwipeBackground(
          read: unread,
          alignment: AlignmentDirectional.centerStart,
        ),
        secondaryBackground: _SwipeBackground(
          read: unread,
          alignment: AlignmentDirectional.centerEnd,
        ),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 250),
          opacity: unread || expanded ? 1 : palette.readOpacity,
          child: card,
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.notice});

  final Notice notice;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    final size = s.xxl + s.sm;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.palette.iconTileBackground,
        borderRadius: BorderRadius.circular(s.radiusSm),
      ),
      child: Icon(
        notice.category.icon,
        size: s.xl,
        color: notice.isUnread
            ? context.colors.primary
            : context.palette.mutedText,
      ),
    );
  }
}

class _ExpandedBody extends StatelessWidget {
  const _ExpandedBody({required this.notice, required this.lang});

  final Notice notice;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Padding(
      padding: EdgeInsets.only(top: s.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notice.bodyFor(lang),
            style: context.text.bodyMedium?.copyWith(height: 1.45),
          ),
          if (notice.hasAttachment) ...[
            SizedBox(height: s.md),
            _AttachmentChip(link: notice.link!),
          ],
        ],
      ),
    );
  }
}

/// Bonus: shows that a notice has a link. Opening it would need url_launcher,
/// which was cut. See the README.
class _AttachmentChip extends StatelessWidget {
  const _AttachmentChip({required this.link});

  final String link;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(link);
    final name = uri != null && uri.pathSegments.isNotEmpty
        ? uri.pathSegments.last
        : link;
    return Chip(
      avatar: Icon(Icons.attach_file, size: context.spacing.lg),
      label: Text('${context.tr(LocaleKeys.notices_attachment)} · $name'),
      backgroundColor: context.palette.iconTileBackground,
      side: BorderSide.none,
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.read, required this.alignment});

  /// True when the swipe will mark the notice read.
  final bool read;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final s = context.spacing;
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: s.xl),
      decoration: BoxDecoration(
        color: context.colors.primaryContainer,
        borderRadius: BorderRadius.circular(s.radiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            read
                ? Icons.mark_email_read_outlined
                : Icons.mark_email_unread_outlined,
            color: context.colors.onPrimaryContainer,
          ),
          SizedBox(width: s.sm),
          Text(
            read
                ? context.tr(LocaleKeys.notices_mark_read)
                : context.tr(LocaleKeys.notices_mark_unread),
            style: context.text.labelLarge?.copyWith(
              color: context.colors.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
