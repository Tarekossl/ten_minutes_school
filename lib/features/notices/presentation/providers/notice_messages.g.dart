// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_messages.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NoticeMessages)
final noticeMessagesProvider = NoticeMessagesProvider._();

final class NoticeMessagesProvider
    extends $NotifierProvider<NoticeMessages, NoticeMessage?> {
  NoticeMessagesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeMessagesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeMessagesHash();

  @$internal
  @override
  NoticeMessages create() => NoticeMessages();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeMessage? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeMessage?>(value),
    );
  }
}

String _$noticeMessagesHash() => r'088e838e6b76ef8d1603f2ad2ebbb91b72cf9d35';

abstract class _$NoticeMessages extends $Notifier<NoticeMessage?> {
  NoticeMessage? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeMessage?, NoticeMessage?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeMessage?, NoticeMessage?>,
              NoticeMessage?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
