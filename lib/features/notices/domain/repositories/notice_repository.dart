import '../entities/notices_feed.dart';

/// The contract the presentation layer depends on.
///
/// The implementation lives in `data/` and is wired in through a provider, so
/// screens never import the data layer. Every method throws a `NoticeFailure`
/// on error, never a raw exception.
abstract interface class NoticeRepository {
  /// `GET /notices`, or `GET /notices?filter=unread` when [unreadOnly] is true.
  Future<NoticesFeed> fetchNotices({bool unreadOnly = false});

  /// `POST /notices/{id}/read`.
  Future<void> markRead(String id);

  /// `POST /notices/{id}/unread`. Not in the brief's API table; added for the
  /// bonus "swipe to mark unread".
  Future<void> markUnread(String id);

  /// `POST /notices/read-all`. Returns how many notices changed.
  Future<int> markAllRead();
}
