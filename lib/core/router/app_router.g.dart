// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app has one screen. Opening a notice expands it in place, so there is
/// no detail route. go_router is still used so deep links and new screens can
/// be added later without changing `app.dart`.

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// The app has one screen. Opening a notice expands it in place, so there is
/// no detail route. go_router is still used so deep links and new screens can
/// be added later without changing `app.dart`.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// The app has one screen. Opening a notice expands it in place, so there is
  /// no detail route. go_router is still used so deep links and new screens can
  /// be added later without changing `app.dart`.
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'95cc10d7afae9a4f10b6093eb452b2162be43c74';
