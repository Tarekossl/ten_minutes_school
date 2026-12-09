import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../domain/entities/notice_category.dart';
import '../../domain/entities/notice_filter.dart';

// Labels take a BuildContext on purpose: `context.tr` makes the calling
// widget rebuild when the language changes. A context-free `.tr()` would leave
// const widgets showing the old language.

extension NoticeCategoryUi on NoticeCategory {
  String label(BuildContext context) => context.tr(switch (this) {
    NoticeCategory.exams => LocaleKeys.categories_exams,
    NoticeCategory.classes => LocaleKeys.categories_classes,
    NoticeCategory.general => LocaleKeys.categories_general,
  });

  IconData get icon => switch (this) {
    NoticeCategory.exams => Icons.assignment_outlined,
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.general => Icons.campaign_outlined,
  };
}

extension NoticeFilterUi on NoticeFilter {
  String label(BuildContext context) => context.tr(switch (this) {
    NoticeFilter.all => LocaleKeys.filters_all,
    NoticeFilter.unread => LocaleKeys.filters_unread,
    NoticeFilter.exams => LocaleKeys.filters_exams,
    NoticeFilter.classes => LocaleKeys.filters_classes,
    NoticeFilter.general => LocaleKeys.filters_general,
  });
}
