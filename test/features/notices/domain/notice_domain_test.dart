import 'package:flutter_test/flutter_test.dart';
import 'package:ten_minutes_school/features/notices/domain/entities/notice.dart';
import 'package:ten_minutes_school/features/notices/domain/entities/notice_category.dart';
import 'package:ten_minutes_school/features/notices/domain/entities/notice_filter.dart';
import 'package:ten_minutes_school/features/notices/domain/entities/notices_feed.dart';

Notice _notice(
  String id, {
  NoticeCategory category = NoticeCategory.general,
  bool isRead = false,
  String? link,
}) => Notice(
  id: id,
  category: category,
  titleEn: 'Title $id',
  titleBn: 'শিরোনাম $id',
  bodyEn: 'Body $id',
  bodyBn: 'বিবরণ $id',
  publishedAt: DateTime.utc(2026, 12, 9),
  isRead: isRead,
  link: link,
);

void main() {
  final notices = [
    _notice('a', category: NoticeCategory.exams),
    _notice('b', category: NoticeCategory.classes, isRead: true),
    _notice('c', category: NoticeCategory.general),
    _notice('d', category: NoticeCategory.exams, isRead: true),
  ];

  group('Notice', () {
    test('picks title and body by language, falling back to English', () {
      final n = _notice('x');
      expect(n.titleFor('bn'), 'শিরোনাম x');
      expect(n.bodyFor('bn'), 'বিবরণ x');
      expect(n.titleFor('en'), 'Title x');
      expect(n.titleFor('fr'), 'Title x');
    });

    test('hasAttachment is true only for a non-empty link', () {
      expect(_notice('x').hasAttachment, isFalse);
      expect(_notice('x', link: '').hasAttachment, isFalse);
      expect(_notice('x', link: 'https://example.com').hasAttachment, isTrue);
    });

    test('copyWith flips read state without touching other fields', () {
      final n = _notice('x');
      final read = n.copyWith(isRead: true);
      expect(read.isRead, isTrue);
      expect(read.isUnread, isFalse);
      expect(read.copyWith(isRead: false), n);
    });
  });

  group('NoticeFilter', () {
    List<String> ids(NoticeFilter f) =>
        f.apply(notices).map((n) => n.id).toList();

    test('all keeps everything', () {
      expect(ids(NoticeFilter.all), ['a', 'b', 'c', 'd']);
    });

    test('unread keeps only unread notices', () {
      expect(ids(NoticeFilter.unread), ['a', 'c']);
    });

    test('category filters keep only that category', () {
      expect(ids(NoticeFilter.exams), ['a', 'd']);
      expect(ids(NoticeFilter.classes), ['b']);
      expect(ids(NoticeFilter.general), ['c']);
    });
  });

  test('NoticesFeed counts unread notices', () {
    final feed = NoticesFeed(serverTime: DateTime.utc(2026), notices: notices);
    expect(feed.unreadCount, 2);
    expect(feed.isEmpty, isFalse);
  });
}
