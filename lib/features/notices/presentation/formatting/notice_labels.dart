import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../domain/entities/notice_category.dart';
import '../../domain/entities/notice_filter.dart';

extension NoticeCategoryUi on NoticeCategory {
  String get label => switch (this) {
    NoticeCategory.exams => LocaleKeys.categories_exams.tr(),
    NoticeCategory.classes => LocaleKeys.categories_classes.tr(),
    NoticeCategory.general => LocaleKeys.categories_general.tr(),
  };

  IconData get icon => switch (this) {
    NoticeCategory.exams => Icons.assignment_outlined,
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.general => Icons.campaign_outlined,
  };
}

extension NoticeFilterUi on NoticeFilter {
  String get label => switch (this) {
    NoticeFilter.all => LocaleKeys.filters_all.tr(),
    NoticeFilter.unread => LocaleKeys.filters_unread.tr(),
    NoticeFilter.exams => LocaleKeys.filters_exams.tr(),
    NoticeFilter.classes => LocaleKeys.filters_classes.tr(),
    NoticeFilter.general => LocaleKeys.filters_general.tr(),
  };
}
