import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/entities/notices_feed.dart';
import '../../domain/failures/notice_failure.dart';
import '../../domain/repositories/notice_repository.dart';
import 'notice_messages.dart';
import 'notice_repository_provider.dart';

part 'notices_controller.g.dart';

/// Turns off Riverpod 3's automatic retry. By default a failed load would be
/// retried quietly in the background, hiding the error state. The brief wants
/// a visible "Couldn't load notices" with an explicit Retry button instead.
Duration? noAutoRetry(int retryCount, Object error) => null;

/// Owns the notice list and every read-state change.
///
/// Every change is **optimistic**: the UI updates at once, the save runs in
/// the background, and on failure only the notices that save touched are
/// rolled back, then a [NoticeMessage] asks the screen for a snackbar with
/// Retry.
///
/// **Double taps:** each notice has at most one save in flight
/// ([_inflight]), and "Mark all read" runs one at a time ([_markAll]). A second
/// tap while a save is running is ignored. Retry and Undo wait for it instead.
@Riverpod(keepAlive: true, retry: noAutoRetry)
class NoticesController extends _$NoticesController {
  final Map<String, Future<void>> _inflight = {};
  Future<void>? _markAll;

  NoticeRepository get _repo => ref.read(noticeRepositoryProvider);

  @override
  Future<NoticesFeed> build() =>
      ref.watch(noticeRepositoryProvider).fetchNotices();

  // Loading.

  /// Pull to refresh. The current list stays on screen while it loads. If the
  /// refresh fails, the list is kept and a snackbar is shown instead of the
  /// full error screen.
  Future<void> refresh() async {
    if (!state.hasValue) return retry();
    try {
      final feed = await _repo.fetchNotices();
      if (!ref.mounted) return;
      state = AsyncData(_keepPendingChanges(feed));
    } on NoticeFailure {
      if (ref.mounted) _emit(RefreshFailed());
    }
  }

  /// A load from scratch: skeleton, then data or the error state. Used by the
  /// error state's Retry button.
  Future<void> retry() async {
    state = const AsyncLoading();
    final next = await AsyncValue.guard(_repo.fetchNotices);
    if (ref.mounted) state = next;
  }

  /// A freshly fetched list may not include a save that is still in flight,
  /// so those notices keep their optimistic value.
  NoticesFeed _keepPendingChanges(NoticesFeed fresh) {
    final current = state.value;
    if (current == null || _inflight.isEmpty) return fresh;
    final local = {for (final n in current.notices) n.id: n.isRead};
    return fresh.copyWith(
      notices: [
        for (final n in fresh.notices)
          if (_inflight.containsKey(n.id) && local[n.id] != null)
            n.copyWith(isRead: local[n.id]!)
          else
            n,
      ],
    );
  }

  // Read state.

  /// Called when a notice is opened. A second call while the first save is in
  /// flight is ignored.
  Future<void> markRead(String id) {
    if (_inflight.containsKey(id)) return Future.value();
    return _setRead(id, read: true);
  }

  /// Swipe: flips the read state and asks for an Undo snackbar.
  Future<void> toggleRead(String id) {
    final notice = _find(id);
    if (notice == null || _inflight.containsKey(id) || _markAll != null) {
      return Future.value();
    }
    final read = notice.isUnread;
    _emit(read ? MarkedRead(id) : MarkedUnread(id));
    return _setRead(id, read: read);
  }

  /// Retry and Undo. Waits for any save still running on this notice, then
  /// applies the change.
  Future<void> setRead(String id, {required bool read}) async {
    await _inflight[id];
    await _markAll;
    if (!ref.mounted) return;
    await _setRead(id, read: read);
  }

  Future<void> markAllRead() async {
    if (_markAll != null) return;
    final op = _runMarkAll();
    _markAll = op;
    try {
      await op;
    } finally {
      _markAll = null;
    }
  }

  // Internals.

  Future<void> _setRead(String id, {required bool read}) {
    final notice = _find(id);
    if (notice == null || notice.isRead == read) return Future.value();

    _patch({id}, read: read);
    final op = _save(id, read: read);
    _inflight[id] = op;
    op.whenComplete(() {
      if (identical(_inflight[id], op)) _inflight.remove(id);
    });
    return op;
  }

  Future<void> _save(String id, {required bool read}) async {
    try {
      await (read ? _repo.markRead(id) : _repo.markUnread(id));
    } on NoticeFailure {
      if (!ref.mounted) return;
      _patch({id}, read: !read);
      _emit(read ? MarkReadFailed(id) : MarkUnreadFailed(id));
    }
  }

  Future<void> _runMarkAll() async {
    final feed = state.value;
    if (feed == null) return;

    // Notices with their own save in flight are left to that save.
    final ids = {
      for (final n in feed.notices)
        if (n.isUnread && !_inflight.containsKey(n.id)) n.id,
    };
    if (ids.isEmpty && _inflight.isEmpty) return;

    _patch(ids, read: true);
    // Let single saves finish first, so their results cannot overwrite this.
    await Future.wait(_inflight.values.toList());

    try {
      await _repo.markAllRead();
      if (ref.mounted) _patchAll(read: true);
    } on NoticeFailure {
      if (!ref.mounted) return;
      _patch(ids, read: false);
      _emit(MarkAllReadFailed());
    }
  }

  Notice? _find(String id) {
    for (final n in state.value?.notices ?? const <Notice>[]) {
      if (n.id == id) return n;
    }
    return null;
  }

  void _patch(Set<String> ids, {required bool read}) {
    final feed = state.value;
    if (feed == null || ids.isEmpty) return;
    state = AsyncData(
      feed.copyWith(
        notices: [
          for (final n in feed.notices)
            ids.contains(n.id) ? n.copyWith(isRead: read) : n,
        ],
      ),
    );
  }

  void _patchAll({required bool read}) {
    final feed = state.value;
    if (feed == null) return;
    _patch({for (final n in feed.notices) n.id}, read: read);
  }

  void _emit(NoticeMessage message) =>
      ref.read(noticeMessagesProvider.notifier).show(message);
}
