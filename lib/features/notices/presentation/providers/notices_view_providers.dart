import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_filter.dart';
import 'notices_controller.dart';

part 'notices_view_providers.g.dart';

/// The selected filter chip.
@riverpod
class SelectedFilter extends _$SelectedFilter {
  @override
  NoticeFilter build() => NoticeFilter.all;

  void select(NoticeFilter filter) => state = filter;
}

/// The id of the notice opened in place, if any. One at a time, as in the
/// wireframe.
@riverpod
class ExpandedNotice extends _$ExpandedNotice {
  @override
  String? build() => null;

  void toggle(String id) => state = state == id ? null : id;

  void collapse() => state = null;
}

/// The unread count shown in the badge. It counts down as soon as a notice is
/// opened, because the controller updates optimistically.
@riverpod
int unreadCount(Ref ref) =>
    ref.watch(noticesControllerProvider).value?.unreadCount ?? 0;

/// The notices that pass the selected filter.
///
/// The open notice always stays visible. Otherwise, opening a notice under
/// the Unread filter would mark it read and hide it while you read it.
@riverpod
List<Notice> visibleNotices(Ref ref) {
  final feed = ref.watch(noticesControllerProvider).value;
  if (feed == null) return const [];
  final filter = ref.watch(selectedFilterProvider);
  final expandedId = ref.watch(expandedNoticeProvider);
  return [
    for (final n in feed.notices)
      if (filter.matches(n) || n.id == expandedId) n,
  ];
}
