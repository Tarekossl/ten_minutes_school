// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns the notice list and every read-state change.
///
/// Every change is **optimistic**: the UI updates at once, the save runs in
/// the background, and on failure only the notices that save touched are
/// rolled back, then a [NoticeMessage] asks the screen for a snackbar with
/// Retry.
///
/// **Double taps:** each notice has at most one save in flight
/// ([_inflight]), and "Mark all read" runs one at a time ([_markAll]). A second
/// tap while a save is running is ignored. Retry and Undo wait for it instead.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Owns the notice list and every read-state change.
///
/// Every change is **optimistic**: the UI updates at once, the save runs in
/// the background, and on failure only the notices that save touched are
/// rolled back, then a [NoticeMessage] asks the screen for a snackbar with
/// Retry.
///
/// **Double taps:** each notice has at most one save in flight
/// ([_inflight]), and "Mark all read" runs one at a time ([_markAll]). A second
/// tap while a save is running is ignored. Retry and Undo wait for it instead.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticesFeed> {
  /// Owns the notice list and every read-state change.
  ///
  /// Every change is **optimistic**: the UI updates at once, the save runs in
  /// the background, and on failure only the notices that save touched are
  /// rolled back, then a [NoticeMessage] asks the screen for a snackbar with
  /// Retry.
  ///
  /// **Double taps:** each notice has at most one save in flight
  /// ([_inflight]), and "Mark all read" runs one at a time ([_markAll]). A second
  /// tap while a save is running is ignored. Retry and Undo wait for it instead.
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutoRetry,
        name: r'noticesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'648cadfac9922bf3dcce11146f56ac3a1b44ecc4';

/// Owns the notice list and every read-state change.
///
/// Every change is **optimistic**: the UI updates at once, the save runs in
/// the background, and on failure only the notices that save touched are
/// rolled back, then a [NoticeMessage] asks the screen for a snackbar with
/// Retry.
///
/// **Double taps:** each notice has at most one save in flight
/// ([_inflight]), and "Mark all read" runs one at a time ([_markAll]). A second
/// tap while a save is running is ignored. Retry and Undo wait for it instead.

abstract class _$NoticesController extends $AsyncNotifier<NoticesFeed> {
  FutureOr<NoticesFeed> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticesFeed>, NoticesFeed>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticesFeed>, NoticesFeed>,
              AsyncValue<NoticesFeed>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
