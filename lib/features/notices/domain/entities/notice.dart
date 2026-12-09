import 'package:freezed_annotation/freezed_annotation.dart';

import 'notice_category.dart';

part 'notice.freezed.dart';

/// A single notice as the app sees it.
///
/// This is a pure domain object. JSON mapping lives in the data layer's DTO,
/// so the domain does not depend on the shape of the API.
@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,

    /// An optional attachment link, shown as a chip on the card.
    String? link,
  }) = _Notice;

  bool get isUnread => !isRead;
  bool get hasAttachment => link != null && link!.isNotEmpty;

  /// Title in the given language. Any language other than Bangla falls back to
  /// English.
  String titleFor(String languageCode) =>
      languageCode == 'bn' ? titleBn : titleEn;

  /// Body in the given language. Any language other than Bangla falls back to
  /// English.
  String bodyFor(String languageCode) => languageCode == 'bn' ? bodyBn : bodyEn;
}
