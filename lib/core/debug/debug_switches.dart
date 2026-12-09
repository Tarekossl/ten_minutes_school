import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debug_switches.freezed.dart';
part 'debug_switches.g.dart';

/// Switches that make the mock API misbehave on purpose, so the error state
/// and the rollback can be shown. Nothing fails at random.
@freezed
abstract class DebugSwitches with _$DebugSwitches {
  const factory DebugSwitches({
    /// The next `GET /notices` fails once, then this turns itself off.
    @Default(false) bool failNextLoad,

    /// The next save (read, unread, read-all) fails once, then this turns
    /// itself off.
    @Default(false) bool failNextSave,

    /// Every `GET /notices` returns an empty list while this is on.
    @Default(false) bool emptyResponse,
  }) = _DebugSwitches;
}

/// Lives in `core/` so the debug menu (presentation) can flip the switches and
/// the mock API (data) can read them, without either layer importing the
/// other.
@Riverpod(keepAlive: true)
class DebugSwitchesController extends _$DebugSwitchesController {
  @override
  DebugSwitches build() => const DebugSwitches();

  void setFailNextLoad(bool value) =>
      state = state.copyWith(failNextLoad: value);

  void setFailNextSave(bool value) =>
      state = state.copyWith(failNextSave: value);

  void setEmptyResponse(bool value) =>
      state = state.copyWith(emptyResponse: value);

  /// Returns true at most once per arming, then turns the switch off.
  bool takeFailNextLoad() {
    if (!state.failNextLoad) return false;
    state = state.copyWith(failNextLoad: false);
    return true;
  }

  /// Returns true at most once per arming, then turns the switch off.
  bool takeFailNextSave() {
    if (!state.failNextSave) return false;
    state = state.copyWith(failNextSave: false);
    return true;
  }

  bool get returnEmpty => state.emptyResponse;
}
