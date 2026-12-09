// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(readStateStore)
final readStateStoreProvider = ReadStateStoreProvider._();

final class ReadStateStoreProvider
    extends $FunctionalProvider<ReadStateStore, ReadStateStore, ReadStateStore>
    with $Provider<ReadStateStore> {
  ReadStateStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readStateStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readStateStoreHash();

  @$internal
  @override
  $ProviderElement<ReadStateStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReadStateStore create(Ref ref) {
    return readStateStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReadStateStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReadStateStore>(value),
    );
  }
}

String _$readStateStoreHash() => r'a41e9726ea52d7aee13ef36a486da01384e06444';

@ProviderFor(mockNoticeServer)
final mockNoticeServerProvider = MockNoticeServerProvider._();

final class MockNoticeServerProvider
    extends
        $FunctionalProvider<
          MockNoticeServer,
          MockNoticeServer,
          MockNoticeServer
        >
    with $Provider<MockNoticeServer> {
  MockNoticeServerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockNoticeServerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockNoticeServerHash();

  @$internal
  @override
  $ProviderElement<MockNoticeServer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MockNoticeServer create(Ref ref) {
    return mockNoticeServer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MockNoticeServer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MockNoticeServer>(value),
    );
  }
}

String _$mockNoticeServerHash() => r'b8c723e3ab4754d88b72fbd54219bfebf59a4250';

@ProviderFor(noticesDio)
final noticesDioProvider = NoticesDioProvider._();

final class NoticesDioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  NoticesDioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesDioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesDioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return noticesDio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$noticesDioHash() => r'9a1922acf9d5ee4bca29e9304a9b98851dd543ff';

@ProviderFor(noticeRepositoryImpl)
final noticeRepositoryImplProvider = NoticeRepositoryImplProvider._();

final class NoticeRepositoryImplProvider
    extends
        $FunctionalProvider<
          NoticeRepository,
          NoticeRepository,
          NoticeRepository
        >
    with $Provider<NoticeRepository> {
  NoticeRepositoryImplProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRepositoryImplProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRepositoryImplHash();

  @$internal
  @override
  $ProviderElement<NoticeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticeRepository create(Ref ref) {
    return noticeRepositoryImpl(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeRepository>(value),
    );
  }
}

String _$noticeRepositoryImplHash() =>
    r'9ba5e4cf962e4f37c66464a9a2cf8bf272bc8cac';
