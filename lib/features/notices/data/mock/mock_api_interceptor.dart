import 'dart:convert';

import 'package:dio/dio.dart';

import 'mock_api_config.dart';
import 'mock_notice_server.dart';

/// A Dio interceptor that answers every request from [MockNoticeServer]
/// instead of the network.
///
/// It behaves like a real HTTP client:
/// - when the device is offline, the request fails with a connection error
///   (this is how the "turn off the internet" check works);
/// - status codes of 400 and up become `DioException.badResponse`;
/// - the body is JSON-encoded and decoded again, so the repository gets the
///   same types it would get from a real server.
class MockApiInterceptor extends Interceptor {
  MockApiInterceptor(
    this._server, {
    required this._isOnline,
    this.offlineDelay = MockApiConfig.offlineDelay,
  });

  final MockNoticeServer _server;
  final Future<bool> Function() _isOnline;
  final Duration offlineDelay;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!await _isOnline()) {
      await Future<void>.delayed(offlineDelay);
      handler.reject(
        DioException.connectionError(
          requestOptions: options,
          reason: 'Device is offline',
        ),
      );
      return;
    }

    try {
      final result = await _server.handle(options.method, options.uri);
      final response = Response<Object?>(
        requestOptions: options,
        statusCode: result.statusCode,
        data: jsonDecode(jsonEncode(result.body)),
      );

      if (result.isSuccess) {
        handler.resolve(response);
      } else {
        handler.reject(
          DioException.badResponse(
            statusCode: result.statusCode,
            requestOptions: options,
            response: response,
          ),
        );
      }
    } on Object catch (error, stackTrace) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }
}
