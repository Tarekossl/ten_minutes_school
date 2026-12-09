// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_view_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The selected filter chip.

@ProviderFor(SelectedFilter)
final selectedFilterProvider = SelectedFilterProvider._();

/// The selected filter chip.
final class SelectedFilterProvider
    extends $NotifierProvider<SelectedFilter, NoticeFilter> {
  /// The selected filter chip.
  SelectedFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedFilterHash();

  @$internal
  @override
  SelectedFilter create() => SelectedFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeFilter>(value),
    );
  }
}

String _$selectedFilterHash() => r'56777d7ca3c39f4ab5aa9d5eabd8f9c7c5a91ef0';

/// The selected filter chip.

abstract class _$SelectedFilter extends $Notifier<NoticeFilter> {
  NoticeFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeFilter, NoticeFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeFilter, NoticeFilter>,
              NoticeFilter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The id of the notice opened in place, if any. One at a time, as in the
/// wireframe.

@ProviderFor(ExpandedNotice)
final expandedNoticeProvider = ExpandedNoticeProvider._();

/// The id of the notice opened in place, if any. One at a time, as in the
/// wireframe.
final class ExpandedNoticeProvider
    extends $NotifierProvider<ExpandedNotice, String?> {
  /// The id of the notice opened in place, if any. One at a time, as in the
  /// wireframe.
  ExpandedNoticeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expandedNoticeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expandedNoticeHash();

  @$internal
  @override
  ExpandedNotice create() => ExpandedNotice();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$expandedNoticeHash() => r'5a1c714b1f21286be1ac0ced37efa38202d52bd3';

/// The id of the notice opened in place, if any. One at a time, as in the
/// wireframe.

abstract class _$ExpandedNotice extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The unread count shown in the badge. It counts down as soon as a notice is
/// opened, because the controller updates optimistically.

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountProvider._();

/// The unread count shown in the badge. It counts down as soon as a notice is
/// opened, because the controller updates optimistically.

final class UnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// The unread count shown in the badge. It counts down as soon as a notice is
  /// opened, because the controller updates optimistically.
  UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadCountHash() => r'88cb84da2bf2972ae7e4b65b621c492a814b9ed9';

/// The notices that pass the selected filter.
///
/// The open notice always stays visible. Otherwise, opening a notice under
/// the Unread filter would mark it read and hide it while you read it.

@ProviderFor(visibleNotices)
final visibleNoticesProvider = VisibleNoticesProvider._();

/// The notices that pass the selected filter.
///
/// The open notice always stays visible. Otherwise, opening a notice under
/// the Unread filter would mark it read and hide it while you read it.

final class VisibleNoticesProvider
    extends $FunctionalProvider<List<Notice>, List<Notice>, List<Notice>>
    with $Provider<List<Notice>> {
  /// The notices that pass the selected filter.
  ///
  /// The open notice always stays visible. Otherwise, opening a notice under
  /// the Unread filter would mark it read and hide it while you read it.
  VisibleNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visibleNoticesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visibleNoticesHash();

  @$internal
  @override
  $ProviderElement<List<Notice>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Notice> create(Ref ref) {
    return visibleNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Notice> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Notice>>(value),
    );
  }
}

String _$visibleNoticesHash() => r'2c93c8c81c11f9dbad0f5e6b04d1b14be3acbced';
