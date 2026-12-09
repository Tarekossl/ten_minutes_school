import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ten_minutes_school/features/notices/data/local/read_state_store.dart';
import 'package:ten_minutes_school/features/notices/data/mock/mock_api_config.dart';
import 'package:ten_minutes_school/features/notices/data/mock/mock_api_interceptor.dart';
import 'package:ten_minutes_school/features/notices/data/mock/mock_notice_server.dart';
import 'package:ten_minutes_school/features/notices/data/notice_repository_impl.dart';
import 'package:ten_minutes_school/features/notices/data/sources/notice_api.dart';
import 'package:ten_minutes_school/features/notices/domain/entities/notice_category.dart';
import 'package:ten_minutes_school/features/notices/domain/failures/notice_failure.dart';

void main() {
  final json = File('assets/mock/notices.json').readAsStringSync();

  late bool online;
  late bool failLoad;
  late bool failSave;
  late NoticeRepositoryImpl repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final store = ReadStateStore(await SharedPreferences.getInstance());
    online = true;
    failLoad = false;
    failSave = false;

    final server = MockNoticeServer(
      loadJson: () async => json,
      store: store,
      takeFailNextLoad: () {
        final v = failLoad;
        failLoad = false;
        return v;
      },
      takeFailNextSave: () {
        final v = failSave;
        failSave = false;
        return v;
      },
      returnEmpty: () => false,
      loadDelay: Duration.zero,
      saveDelay: Duration.zero,
    );
    final dio = Dio(BaseOptions(baseUrl: MockApiConfig.baseUrl))
      ..interceptors.add(
        MockApiInterceptor(
          server,
          isOnline: () async => online,
          offlineDelay: Duration.zero,
        ),
      );
    repo = NoticeRepositoryImpl(NoticeApi(dio));
  });

  test('fetchNotices maps the response into domain notices', () async {
    final feed = await repo.fetchNotices();
    expect(feed.notices, hasLength(12));

    final n1 = feed.notices.firstWhere((n) => n.id == 'n_001');
    expect(n1.category, NoticeCategory.classes);
    expect(n1.titleEn, 'Class rescheduled');
    expect(n1.titleBn, 'ক্লাসের সময় পরিবর্তন');
    expect(n1.isUnread, isTrue);

    final n6 = feed.notices.firstWhere((n) => n.id == 'n_006');
    expect(n6.hasAttachment, isTrue);
    expect(feed.unreadCount, 5);
  });

  test('fetchNotices(unreadOnly) returns only unread notices', () async {
    final feed = await repo.fetchNotices(unreadOnly: true);
    expect(feed.notices.every((n) => n.isUnread), isTrue);
  });

  test('markRead, markUnread and markAllRead round-trip', () async {
    await repo.markRead('n_001');
    expect((await repo.fetchNotices()).unreadCount, 4);

    await repo.markUnread('n_001');
    expect((await repo.fetchNotices()).unreadCount, 5);

    expect(await repo.markAllRead(), 5);
    expect((await repo.fetchNotices()).unreadCount, 0);
  });

  test('offline becomes NetworkFailure', () async {
    online = false;
    await expectLater(repo.fetchNotices(), throwsA(isA<NetworkFailure>()));
    await expectLater(repo.markRead('n_001'), throwsA(isA<NetworkFailure>()));
  });

  test('a forced load failure becomes ServerFailure, then recovers', () async {
    failLoad = true;
    await expectLater(repo.fetchNotices(), throwsA(isA<ServerFailure>()));
    expect((await repo.fetchNotices()).notices, hasLength(12));
  });

  test('a forced save failure becomes ServerFailure', () async {
    failSave = true;
    await expectLater(repo.markRead('n_001'), throwsA(isA<ServerFailure>()));
    failSave = true;
    await expectLater(repo.markAllRead(), throwsA(isA<ServerFailure>()));
  });

  test('an unknown id becomes ServerFailure', () async {
    await expectLater(repo.markRead('nope'), throwsA(isA<ServerFailure>()));
  });
}
