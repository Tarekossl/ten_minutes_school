import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Saves the read flag of every notice on the device, so read state survives
/// an app restart.
///
/// Stored as one JSON map under a versioned key, for example
/// `{"n_001": true, "n_003": false}`.
class ReadStateStore {
  ReadStateStore(this._prefs);

  static const _key = 'notices.read_flags.v1';

  final SharedPreferences _prefs;

  /// Returns the saved flags, or an empty map if nothing is saved or the saved
  /// value is corrupt.
  Map<String, bool> load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return {};
      return {
        for (final MapEntry(:key, :value) in decoded.entries)
          if (value is bool) key: value,
      };
    } on FormatException {
      return {};
    }
  }

  Future<void> save(Map<String, bool> flags) =>
      _prefs.setString(_key, jsonEncode(flags));
}
