import 'notice.dart';
import 'notice_category.dart';

/// The filter chips above the list, in display order. Only one is selected at
/// a time, as in the wireframe.
enum NoticeFilter {
  all,
  unread,
  exams(NoticeCategory.exams),
  classes(NoticeCategory.classes),
  general(NoticeCategory.general);

  const NoticeFilter([this.category]);

  /// The category this chip narrows to, or null for All and Unread.
  final NoticeCategory? category;

  bool matches(Notice notice) => switch (this) {
    NoticeFilter.all => true,
    NoticeFilter.unread => notice.isUnread,
    _ => notice.category == category,
  };

  List<Notice> apply(List<Notice> notices) =>
      this == NoticeFilter.all ? notices : notices.where(matches).toList();
}
