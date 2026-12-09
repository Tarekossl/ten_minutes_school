import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_messages.g.dart';

/// One-off events the screen turns into a snackbar.
///
/// The constructors are deliberately not `const`: each event is a new object,
/// so the same message sent twice in a row still reaches `ref.listen`.
sealed class NoticeMessage {
  NoticeMessage();
}

/// A mark-as-read save failed and the notice was rolled back to unread.
final class MarkReadFailed extends NoticeMessage {
  MarkReadFailed(this.id);
  final String id;
}

/// A mark-as-unread save failed and the notice was rolled back to read.
final class MarkUnreadFailed extends NoticeMessage {
  MarkUnreadFailed(this.id);
  final String id;
}

/// "Mark all read" failed and the notices it changed were rolled back.
final class MarkAllReadFailed extends NoticeMessage {
  MarkAllReadFailed();
}

/// Pull-to-refresh failed. The current list is kept on screen.
final class RefreshFailed extends NoticeMessage {
  RefreshFailed();
}

/// A swipe marked a notice read. The snackbar offers Undo.
final class MarkedRead extends NoticeMessage {
  MarkedRead(this.id);
  final String id;
}

/// A swipe marked a notice unread. The snackbar offers Undo.
final class MarkedUnread extends NoticeMessage {
  MarkedUnread(this.id);
  final String id;
}

@Riverpod(keepAlive: true)
class NoticeMessages extends _$NoticeMessages {
  @override
  NoticeMessage? build() => null;

  void show(NoticeMessage message) => state = message;
}
