// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debug_switches.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Lives in `core/` so the debug menu (presentation) can flip the switches and
/// the mock API (data) can read them, without either layer importing the
/// other.

@ProviderFor(DebugSwitchesController)
final debugSwitchesControllerProvider = DebugSwitchesControllerProvider._();

/// Lives in `core/` so the debug menu (presentation) can flip the switches and
/// the mock API (data) can read them, without either layer importing the
/// other.
final class DebugSwitchesControllerProvider
    extends $NotifierProvider<DebugSwitchesController, DebugSwitches> {
  /// Lives in `core/` so the debug menu (presentation) can flip the switches and
  /// the mock API (data) can read them, without either layer importing the
  /// other.
  DebugSwitchesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'debugSwitchesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$debugSwitchesControllerHash();

  @$internal
  @override
  DebugSwitchesController create() => DebugSwitchesController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DebugSwitches value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DebugSwitches>(value),
    );
  }
}

String _$debugSwitchesControllerHash() =>
    r'12238c04db3cbc778f3c1974d073bed4dfe9bf2d';

/// Lives in `core/` so the debug menu (presentation) can flip the switches and
/// the mock API (data) can read them, without either layer importing the
/// other.

abstract class _$DebugSwitchesController extends $Notifier<DebugSwitches> {
  DebugSwitches build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DebugSwitches, DebugSwitches>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DebugSwitches, DebugSwitches>,
              DebugSwitches,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
