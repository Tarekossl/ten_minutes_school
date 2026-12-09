import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/debug/debug_switches.dart';
import '../../../core/storage/shared_preferences_provider.dart';
import '../domain/repositories/notice_repository.dart';
import 'local/read_state_store.dart';
import 'mock/mock_api_config.dart';
import 'mock/mock_api_interceptor.dart';
import 'mock/mock_notice_server.dart';
import 'notice_repository_impl.dart';
import 'sources/notice_api.dart';

part 'notice_data_providers.g.dart';

// Wiring for the data layer. `main.dart` connects
// [noticeRepositoryImplProvider] to the presentation layer's
// `noticeRepositoryProvider`, so screens never import this file.

@Riverpod(keepAlive: true)
ReadStateStore readStateStore(Ref ref) =>
    ReadStateStore(ref.watch(sharedPreferencesProvider));

@Riverpod(keepAlive: true)
MockNoticeServer mockNoticeServer(Ref ref) {
  final debug = ref.read(debugSwitchesControllerProvider.notifier);
  return MockNoticeServer(
    loadJson: () => rootBundle.loadString(MockApiConfig.noticesAsset),
    store: ref.watch(readStateStoreProvider),
    takeFailNextLoad: debug.takeFailNextLoad,
    takeFailNextSave: debug.takeFailNextSave,
    returnEmpty: () => debug.returnEmpty,
  );
}

@Riverpod(keepAlive: true)
Dio noticesDio(Ref ref) {
  final connectivity = Connectivity();
  return Dio(BaseOptions(baseUrl: MockApiConfig.baseUrl))
    ..interceptors.add(
      MockApiInterceptor(
        ref.watch(mockNoticeServerProvider),
        isOnline: () async {
          final results = await connectivity.checkConnectivity();
          return results.any((r) => r != ConnectivityResult.none);
        },
      ),
    );
}

@Riverpod(keepAlive: true)
NoticeRepository noticeRepositoryImpl(Ref ref) =>
    NoticeRepositoryImpl(NoticeApi(ref.watch(noticesDioProvider)));
