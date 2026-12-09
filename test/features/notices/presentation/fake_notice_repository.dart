import 'dart:async';

import 'package:ten_minutes_school/features/notices/domain/entities/notice.dart';
import 'package:ten_minutes_school/features/notices/domain/entities/notice_category.dart';
import 'package:ten_minutes_school/features/notices/domain/entities/notices_feed.dart';
import 'package:ten_minutes_school/features/notices/domain/failures/notice_failure.dart';
import 'package:ten_minutes_school/features/notices/domain/repositories/notice_repository.dart';

Notice testNotice(String id, {bool isRead = false}) => Notice(
  id: id,
  category: NoticeCategory.general,
  titleEn: 'Title $id',
  titleBn: 'শিরোনাম $id',
  bodyEn: 'Body $id',
  bodyBn: 'বিবরণ $id',
  publishedAt: DateTime(2026, 12, 9, 10),
  isRead: isRead,
);

/// A scriptable repository. A save waits on [saveGate] when it is set, so a
/// test can check the optimistic state before the save finishes.
class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository(this.notices);

  List<Notice> notices;
  NoticeFailure? nextFetchError;
  NoticeFailure? nextSaveError;
  Completer<void>? saveGate;

  /// When set, a fetch waits on it, so a test can see the loading state.
  Completer<void>? fetchGate;

  int fetchCalls = 0;
  final List<String> calls = [];

  @override
  Future<NoticesFeed> fetchNotices({bool unreadOnly = false}) async {
    fetchCalls++;
    await fetchGate?.future;
    final error = nextFetchError;
    nextFetchError = null;
    if (error != null) throw error;
    return NoticesFeed(
      serverTime: DateTime(2026, 12, 9, 12),
      notices: [
        for (final n in notices)
          if (!unreadOnly || n.isUnread) n,
      ],
    );
  }

  Future<void> _save(String call, void Function() apply) async {
    calls.add(call);
    await saveGate?.future;
    final error = nextSaveError;
    nextSaveError = null;
    if (error != null) throw error;
    apply();
  }

  void _set(String id, bool read) => notices = [
    for (final n in notices) n.id == id ? n.copyWith(isRead: read) : n,
  ];

  @override
  Future<void> markRead(String id) => _save('read:$id', () => _set(id, true));

  @override
  Future<void> markUnread(String id) =>
      _save('unread:$id', () => _set(id, false));

  @override
  Future<int> markAllRead() async {
    final count = notices.where((n) => n.isUnread).length;
    await _save('read-all', () {
      notices = [for (final n in notices) n.copyWith(isRead: true)];
    });
    return count;
  }
}
