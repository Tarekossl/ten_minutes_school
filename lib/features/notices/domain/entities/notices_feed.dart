import 'package:freezed_annotation/freezed_annotation.dart';

import 'notice.dart';

part 'notices_feed.freezed.dart';

/// The result of one fetch: the notices plus the server's clock.
///
/// "2 h ago" is measured against [serverTime], not the phone's clock, so a
/// wrong device time cannot show a notice from the future.
@freezed
abstract class NoticesFeed with _$NoticesFeed {
  const NoticesFeed._();

  const factory NoticesFeed({
    required DateTime serverTime,
    required List<Notice> notices,
  }) = _NoticesFeed;

  int get unreadCount => notices.where((n) => n.isUnread).length;

  bool get isEmpty => notices.isEmpty;
}
