import 'package:dio/dio.dart';

import '../dto/notice_dtos.dart';

/// A thin wrapper over Dio for the notice endpoints. It sends requests and
/// parses DTOs; mapping errors is the repository's job.
class NoticeApi {
  NoticeApi(this._dio);

  final Dio _dio;

  Future<NoticesResponseDto> getNotices({bool unreadOnly = false}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? const {'filter': 'unread'} : null,
    );
    return NoticesResponseDto.fromJson(res.data!);
  }

  Future<ReadStateResponseDto> markRead(String id) =>
      _post('/notices/$id/read', ReadStateResponseDto.fromJson);

  Future<ReadStateResponseDto> markUnread(String id) =>
      _post('/notices/$id/unread', ReadStateResponseDto.fromJson);

  Future<ReadAllResponseDto> markAllRead() =>
      _post('/notices/read-all', ReadAllResponseDto.fromJson);

  Future<T> _post<T>(
    String path,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final res = await _dio.post<Map<String, dynamic>>(path);
    return fromJson(res.data!);
  }
}
