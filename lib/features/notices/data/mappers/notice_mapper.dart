import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';
import '../../domain/entities/notices_feed.dart';
import '../dto/notice_dtos.dart';

extension NoticeDtoMapper on NoticeDto {
  Notice toDomain() => Notice(
    id: id,
    // An unknown category from the server falls back to General rather than
    // breaking the whole list.
    category:
        NoticeCategory.values.asNameMap()[category] ?? NoticeCategory.general,
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: publishedAt.toLocal(),
    isRead: isRead,
    link: link,
  );
}

extension NoticesResponseDtoMapper on NoticesResponseDto {
  NoticesFeed toDomain() => NoticesFeed(
    serverTime: serverTime.toLocal(),
    notices: [for (final n in notices) n.toDomain()],
  );
}
