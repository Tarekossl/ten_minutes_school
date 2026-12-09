import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice_dtos.freezed.dart';
part 'notice_dtos.g.dart';

// Wire formats of the mock API. Field names become snake_case through
// build.yaml (`field_rename: snake`).

/// One notice as the API sends it.
@freezed
abstract class NoticeDto with _$NoticeDto {
  const factory NoticeDto({
    required String id,
    required String category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
    String? link,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);
}

/// `GET /notices` → `{ server_time, notices: [...] }`
@freezed
abstract class NoticesResponseDto with _$NoticesResponseDto {
  const factory NoticesResponseDto({
    required DateTime serverTime,
    required List<NoticeDto> notices,
  }) = _NoticesResponseDto;

  factory NoticesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseDtoFromJson(json);
}

/// `POST /notices/{id}/read` → `{ id, is_read }`
@freezed
abstract class ReadStateResponseDto with _$ReadStateResponseDto {
  const factory ReadStateResponseDto({
    required String id,
    required bool isRead,
  }) = _ReadStateResponseDto;

  factory ReadStateResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ReadStateResponseDtoFromJson(json);
}

/// `POST /notices/read-all` → `{ updated }`
@freezed
abstract class ReadAllResponseDto with _$ReadAllResponseDto {
  const factory ReadAllResponseDto({required int updated}) =
      _ReadAllResponseDto;

  factory ReadAllResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ReadAllResponseDtoFromJson(json);
}
