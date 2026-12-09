import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/locale_keys.g.dart';
import '../../../core/theme/theme_context.dart';
import '../domain/entities/notice_filter.dart';
import '../domain/entities/notices_feed.dart';
import 'providers/notice_messages.dart';
import 'providers/notices_controller.dart';
import 'providers/notices_view_providers.dart';
import 'widgets/filter_chips_bar.dart';
import 'widgets/notice_card.dart';
import 'widgets/notice_skeleton_list.dart';
import 'widgets/settings_sheet.dart';
import 'widgets/status_view.dart';
import 'widgets/unread_badge.dart';

/// The app's single screen.
///
/// | State     | What shows                                             |
/// |-----------|--------------------------------------------------------|
/// | loading   | skeleton rows                                          |
/// | error     | "Couldn't load notices" + Retry                        |
/// | empty     | "No notices yet"                                       |
/// | data      | chips + list (or "You're all caught up" under Unread)  |
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(noticeMessagesProvider, (_, message) {
      if (message != null) _showMessage(context, ref, message);
    });

    final async = ref.watch(noticesControllerProvider);
    final feed = async.value;
    final hasList = feed != null && !feed.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: _Title(showBadge: hasList),
        actions: [
          if (hasList) const _MarkAllReadButton(),
          IconButton(
            tooltip: LocaleKeys.settings_title.tr(),
            icon: const Icon(Icons.tune),
            onPressed: () => SettingsSheet.show(context),
          ),
        ],
      ),
      body: switch ((feed, async.hasError)) {
        (final NoticesFeed feed, _) => _Loaded(feed: feed),
        (null, true) => const _ErrorBody(),
        (null, false) => const NoticeSkeletonList(),
      },
    );
  }

  void _showMessage(BuildContext context, WidgetRef ref, NoticeMessage msg) {
    final controller = ref.read(noticesControllerProvider.notifier);

    // A failed open rolls back to a closed, unread card, as in the wireframe.
    if (msg case MarkReadFailed(:final id)
        when ref.read(expandedNoticeProvider) == id) {
      ref.read(expandedNoticeProvider.notifier).collapse();
    }

    final (String text, String action, VoidCallback onAction) = switch (msg) {
      MarkReadFailed(:final id) => (
        LocaleKeys.snackbar_mark_read_failed,
        LocaleKeys.snackbar_retry,
        () => controller.setRead(id, read: true),
      ),
      MarkUnreadFailed(:final id) => (
        LocaleKeys.snackbar_mark_unread_failed,
        LocaleKeys.snackbar_retry,
        () => controller.setRead(id, read: false),
      ),
      MarkAllReadFailed() => (
        LocaleKeys.snackbar_mark_all_failed,
        LocaleKeys.snackbar_retry,
        controller.markAllRead,
      ),
      RefreshFailed() => (
        LocaleKeys.snackbar_refresh_failed,
        LocaleKeys.snackbar_retry,
        controller.refresh,
      ),
      MarkedRead(:final id) => (
        LocaleKeys.snackbar_marked_read,
        LocaleKeys.snackbar_undo,
        () => controller.setRead(id, read: false),
      ),
      MarkedUnread(:final id) => (
        LocaleKeys.snackbar_marked_unread,
        LocaleKeys.snackbar_undo,
        () => controller.setRead(id, read: true),
      ),
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text.tr()),
          // Close on its own even though it has an action.
          persist: false,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(label: action.tr(), onPressed: onAction),
        ),
      );
  }
}

class _Title extends ConsumerWidget {
  const _Title({required this.showBadge});

  final bool showBadge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(unreadCountProvider);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(LocaleKeys.notices_title.tr()),
        if (showBadge) ...[
          SizedBox(width: context.spacing.sm),
          UnreadBadge(count: count),
        ],
      ],
    );
  }
}

class _MarkAllReadButton extends ConsumerWidget {
  const _MarkAllReadButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasUnread = ref.watch(unreadCountProvider) > 0;
    return TextButton(
      // Disabled once everything is read. A double tap is also ignored inside
      // the controller.
      onPressed: hasUnread
          ? ref.read(noticesControllerProvider.notifier).markAllRead
          : null,
      child: Text(LocaleKeys.notices_mark_all_read.tr()),
    );
  }
}

class _Loaded extends ConsumerWidget {
  const _Loaded({required this.feed});

  final NoticesFeed feed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(noticesControllerProvider.notifier);

    if (feed.isEmpty) {
      return RefreshIndicator(
        onRefresh: controller.refresh,
        child: StatusView(
          icon: Icons.campaign_outlined,
          title: LocaleKeys.states_empty_title.tr(),
          message: LocaleKeys.states_empty_body.tr(),
        ),
      );
    }

    final s = context.spacing;
    final notices = ref.watch(visibleNoticesProvider);
    final expandedId = ref.watch(expandedNoticeProvider);
    final filter = ref.watch(selectedFilterProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const FilterChipsBar(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: controller.refresh,
            child: notices.isEmpty
                ? _FilterEmpty(filter: filter)
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(s.lg, 0, s.lg, s.xxl),
                    itemCount: notices.length,
                    separatorBuilder: (_, _) => SizedBox(height: s.sm),
                    itemBuilder: (context, i) {
                      final notice = notices[i];
                      final expanded = notice.id == expandedId;
                      return NoticeCard(
                        key: ValueKey(notice.id),
                        notice: notice,
                        now: feed.serverTime,
                        expanded: expanded,
                        onTap: () {
                          ref
                              .read(expandedNoticeProvider.notifier)
                              .toggle(notice.id);
                          if (!expanded && notice.isUnread) {
                            controller.markRead(notice.id);
                          }
                        },
                        onSwipe: () => controller.toggleRead(notice.id),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _FilterEmpty extends StatelessWidget {
  const _FilterEmpty({required this.filter});

  final NoticeFilter filter;

  @override
  Widget build(BuildContext context) {
    return filter == NoticeFilter.unread
        ? StatusView(
            icon: Icons.done_all,
            title: LocaleKeys.states_caught_up_title.tr(),
            message: LocaleKeys.states_caught_up_body.tr(),
          )
        : StatusView(
            icon: Icons.inbox_outlined,
            title: LocaleKeys.states_category_empty_title.tr(),
            message: LocaleKeys.states_category_empty_body.tr(),
          );
  }
}

class _ErrorBody extends ConsumerWidget {
  const _ErrorBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(noticesControllerProvider.notifier);
    return RefreshIndicator(
      onRefresh: controller.retry,
      child: StatusView(
        isError: true,
        icon: Icons.warning_amber_rounded,
        title: LocaleKeys.states_error_title.tr(),
        message: LocaleKeys.states_error_body.tr(),
        actionLabel: LocaleKeys.states_retry.tr(),
        onAction: controller.retry,
      ),
    );
  }
}
