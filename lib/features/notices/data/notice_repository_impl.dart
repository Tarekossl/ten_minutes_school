import 'package:dio/dio.dart';

import '../domain/entities/notices_feed.dart';
import '../domain/failures/notice_failure.dart';
import '../domain/repositories/notice_repository.dart';
import 'mappers/notice_mapper.dart';
import 'sources/notice_api.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this._api);

  final NoticeApi _api;

  @override
  Future<NoticesFeed> fetchNotices({bool unreadOnly = false}) => _guard(
    () async => (await _api.getNotices(unreadOnly: unreadOnly)).toDomain(),
  );

  @override
  Future<void> markRead(String id) => _guard(() async {
    final res = await _api.markRead(id);
    if (res.id != id || !res.isRead) throw const ServerFailure();
  });

  @override
  Future<void> markUnread(String id) => _guard(() async {
    final res = await _api.markUnread(id);
    if (res.id != id || res.isRead) throw const ServerFailure();
  });

  @override
  Future<int> markAllRead() =>
      _guard(() async => (await _api.markAllRead()).updated);

  /// Turns every error into a [NoticeFailure], so callers never see Dio types
  /// or raw messages.
  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on NoticeFailure {
      rethrow;
    } on DioException catch (e) {
      throw switch (e.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => const NetworkFailure(),
        _ => const ServerFailure(),
      };
    } on Object {
      // Bad JSON, a missing field and similar.
      throw const ServerFailure();
    }
  }
}
