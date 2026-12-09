// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The repository as the presentation layer sees it: only the domain
/// interface.
///
/// `main.dart` overrides it with the data layer's implementation, and tests
/// override it with a fake. That keeps the rule "screens never import the data
/// layer" true.

@ProviderFor(noticeRepository)
final noticeRepositoryProvider = NoticeRepositoryProvider._();

/// The repository as the presentation layer sees it: only the domain
/// interface.
///
/// `main.dart` overrides it with the data layer's implementation, and tests
/// override it with a fake. That keeps the rule "screens never import the data
/// layer" true.

final class NoticeRepositoryProvider
    extends
        $FunctionalProvider<
          NoticeRepository,
          NoticeRepository,
          NoticeRepository
        >
    with $Provider<NoticeRepository> {
  /// The repository as the presentation layer sees it: only the domain
  /// interface.
  ///
  /// `main.dart` overrides it with the data layer's implementation, and tests
  /// override it with a fake. That keeps the rule "screens never import the data
  /// layer" true.
  NoticeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRepositoryHash();

  @$internal
  @override
  $ProviderElement<NoticeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticeRepository create(Ref ref) {
    return noticeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeRepository>(value),
    );
  }
}

String _$noticeRepositoryHash() => r'397c33a81b4ac77fdc15c3146a32ca983313ad6a';
