import 'dart:convert';

import '../local/read_state_store.dart';
import 'mock_api_config.dart';

/// A status code and a JSON-shaped body, as a real server would send.
class MockResponse {
  const MockResponse(this.statusCode, this.body);

  final int statusCode;
  final Map<String, Object?> body;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

/// A tiny fake backend that answers the four calls in the brief:
///
/// | Call                        | Returns                              |
/// |-----------------------------|--------------------------------------|
/// | `GET /notices`              | `{ server_time, notices: [...] }`    |
/// | `GET /notices?filter=unread`| same shape, unread notices only      |
/// | `POST /notices/{id}/read`   | `{ id, is_read: true }`              |
/// | `POST /notices/read-all`    | `{ updated: <count> }`               |
///
/// It also answers `POST /notices/{id}/unread`, for the swipe bonus.
///
/// Read flags live in memory, so the next GET returns the new state, and they
/// are saved to [ReadStateStore] so they survive an app restart. Nothing fails
/// at random: only the debug switches cause failures.
class MockNoticeServer {
  MockNoticeServer({
    required this._loadJson,
    required this._store,
    required this._takeFailNextLoad,
    required this._takeFailNextSave,
    required this._returnEmpty,
    this.loadDelay = MockApiConfig.loadDelay,
    this.saveDelay = MockApiConfig.saveDelay,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Future<String> Function() _loadJson;
  final ReadStateStore _store;
  final bool Function() _takeFailNextLoad;
  final bool Function() _takeFailNextSave;
  final bool Function() _returnEmpty;
  final DateTime Function() _clock;

  final Duration loadDelay;
  final Duration saveDelay;

  List<Map<String, dynamic>> _notices = const [];
  final Map<String, bool> _readFlags = {};

  /// The JSON's dates are fixed. Each one is moved forward by (time the server
  /// first loaded − the JSON's `server_time`), so "2 h ago" still reads
  /// "2 h ago" on any day.
  Duration _shift = Duration.zero;
  Future<void>? _loading;

  /// Routes one request. Unknown routes get a 404.
  Future<MockResponse> handle(String method, Uri uri) async {
    final path = uri.pathSegments;

    if (method == 'GET' && _matches(path, ['notices'])) {
      return _getNotices(unreadOnly: uri.queryParameters['filter'] == 'unread');
    }
    if (method == 'POST' && _matches(path, ['notices', 'read-all'])) {
      return _readAll();
    }
    if (method == 'POST' && path.length == 3 && path.first == 'notices') {
      return switch (path[2]) {
        'read' => _setRead(path[1], isRead: true),
        'unread' => _setRead(path[1], isRead: false),
        _ => _notFound,
      };
    }
    return _notFound;
  }

  Future<MockResponse> _getNotices({required bool unreadOnly}) async {
    await Future<void>.delayed(loadDelay);
    if (_takeFailNextLoad()) return _forcedFailure;
    await _ensureLoaded();

    final notices = _currentNotices(unreadOnly: unreadOnly);

    return MockResponse(200, {
      'server_time': _clock().toUtc().toIso8601String(),
      // EMPTY STATE: comment out the next line and uncomment the one after it
      // to see the empty state. The "Return empty list" debug switch does the
      // same at runtime.
      'notices': _returnEmpty() ? const <Object>[] : notices,
      // 'notices': const <Object>[],
    });
  }

  Future<MockResponse> _setRead(String id, {required bool isRead}) async {
    await Future<void>.delayed(saveDelay);
    if (_takeFailNextSave()) return _forcedFailure;
    await _ensureLoaded();

    if (!_readFlags.containsKey(id)) return _notFound;
    _readFlags[id] = isRead;
    await _store.save(_readFlags);
    return MockResponse(200, {'id': id, 'is_read': isRead});
  }

  Future<MockResponse> _readAll() async {
    await Future<void>.delayed(saveDelay);
    if (_takeFailNextSave()) return _forcedFailure;
    await _ensureLoaded();

    final unreadIds = [
      for (final MapEntry(:key, :value) in _readFlags.entries)
        if (!value) key,
    ];
    for (final id in unreadIds) {
      _readFlags[id] = true;
    }
    await _store.save(_readFlags);
    return MockResponse(200, {'updated': unreadIds.length});
  }

  /// Newest first, with live read flags and shifted dates.
  List<Map<String, Object?>> _currentNotices({required bool unreadOnly}) {
    final list = [
      for (final raw in _notices)
        if (!unreadOnly || _readFlags[raw['id']] == false)
          {
            ...raw,
            'is_read': _readFlags[raw['id']],
            'published_at': DateTime.parse(raw['published_at'] as String)
                .add(_shift)
                .toUtc()
                .toIso8601String(),
          },
    ];
    list.sort(
      (a, b) =>
          (b['published_at'] as String).compareTo(a['published_at'] as String),
    );
    return list;
  }

  Future<void> _ensureLoaded() {
    return _loading ??= _load().catchError((Object e) {
      _loading = null; // Let the next request try again.
      throw e;
    });
  }

  Future<void> _load() async {
    final json = jsonDecode(await _loadJson()) as Map<String, dynamic>;
    final anchor = DateTime.parse(json['server_time'] as String);
    _shift = _clock().difference(anchor);
    _notices = (json['notices'] as List).cast<Map<String, dynamic>>();

    _readFlags
      ..clear()
      ..addAll({
        for (final n in _notices) n['id'] as String: n['is_read'] as bool,
      });

    // Saved flags win over the JSON defaults. Unknown ids are ignored.
    for (final MapEntry(:key, :value) in _store.load().entries) {
      if (_readFlags.containsKey(key)) _readFlags[key] = value;
    }
  }

  static bool _matches(List<String> path, List<String> expected) {
    if (path.length != expected.length) return false;
    for (var i = 0; i < path.length; i++) {
      if (path[i] != expected[i]) return false;
    }
    return true;
  }

  static const _notFound = MockResponse(404, {'error': 'not_found'});
  static const _forcedFailure = MockResponse(503, {
    'error': 'service_unavailable',
  });
}
