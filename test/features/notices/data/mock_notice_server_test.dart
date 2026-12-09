import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ten_minutes_school/features/notices/data/local/read_state_store.dart';
import 'package:ten_minutes_school/features/notices/data/mock/mock_notice_server.dart';

/// Test switches the server reads, like the real debug switches.
class _Switches {
  bool failNextLoad = false;
  bool failNextSave = false;
  bool empty = false;

  bool takeLoad() {
    final v = failNextLoad;
    failNextLoad = false;
    return v;
  }

  bool takeSave() {
    final v = failNextSave;
    failNextSave = false;
    return v;
  }
}

void main() {
  final json = File('assets/mock/notices.json').readAsStringSync();
  final now = DateTime.utc(2027, 3, 1, 8);

  late ReadStateStore store;
  late _Switches switches;

  MockNoticeServer newServer() => MockNoticeServer(
    loadJson: () async => json,
    store: store,
    takeFailNextLoad: switches.takeLoad,
    takeFailNextSave: switches.takeSave,
    returnEmpty: () => switches.empty,
    loadDelay: Duration.zero,
    saveDelay: Duration.zero,
    clock: () => now,
  );

  Future<List<Map<String, dynamic>>> getNotices(
    MockNoticeServer server, {
    bool unread = false,
  }) async {
    final res = await server.handle(
      'GET',
      Uri.parse('/notices${unread ? '?filter=unread' : ''}'),
    );
    expect(res.statusCode, 200);
    return (res.body['notices']! as List).cast<Map<String, dynamic>>();
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = ReadStateStore(await SharedPreferences.getInstance());
    switches = _Switches();
  });

  test('GET /notices returns all 12, newest first, with server_time', () async {
    final server = newServer();
    final res = await server.handle('GET', Uri.parse('/notices'));
    final notices = (res.body['notices']! as List).cast<Map<String, dynamic>>();

    expect(res.body['server_time'], now.toIso8601String());
    expect(notices, hasLength(12));
    final dates = notices.map((n) => n['published_at'] as String).toList();
    expect(dates, [...dates]..sort((a, b) => b.compareTo(a)));
  });

  test('dates are shifted so the newest notice is 2 h old', () async {
    final notices = await getNotices(newServer());
    final newest = DateTime.parse(notices.first['published_at'] as String);
    expect(now.difference(newest), const Duration(hours: 2));
  });

  test('GET ?filter=unread returns only unread notices', () async {
    final notices = await getNotices(newServer(), unread: true);
    expect(notices, isNotEmpty);
    expect(notices.every((n) => n['is_read'] == false), isTrue);
  });

  test('POST read changes the next GET and is saved locally', () async {
    final server = newServer();
    final res = await server.handle('POST', Uri.parse('/notices/n_001/read'));
    expect(res.statusCode, 200);
    expect(res.body, {'id': 'n_001', 'is_read': true});

    final notices = await getNotices(server, unread: true);
    expect(notices.map((n) => n['id']), isNot(contains('n_001')));
    expect(store.load()['n_001'], isTrue);
  });

  test('POST unread marks a read notice unread again', () async {
    final server = newServer();
    final res = await server.handle('POST', Uri.parse('/notices/n_002/unread'));
    expect(res.body, {'id': 'n_002', 'is_read': false});
    final unread = await getNotices(server, unread: true);
    expect(unread.map((n) => n['id']), contains('n_002'));
  });

  test('POST read-all returns the count and leaves nothing unread', () async {
    final server = newServer();
    final before = (await getNotices(server, unread: true)).length;
    final res = await server.handle('POST', Uri.parse('/notices/read-all'));
    expect(res.body, {'updated': before});
    expect(await getNotices(server, unread: true), isEmpty);
  });

  test('read state survives a restart (new server, same store)', () async {
    await newServer().handle('POST', Uri.parse('/notices/n_003/read'));
    final restarted = newServer();
    final n3 = (await getNotices(restarted))
        .firstWhere((n) => n['id'] == 'n_003');
    expect(n3['is_read'], isTrue);
  });

  test('fail-next-load fails exactly once', () async {
    final server = newServer();
    switches.failNextLoad = true;
    expect((await server.handle('GET', Uri.parse('/notices'))).statusCode, 503);
    expect((await server.handle('GET', Uri.parse('/notices'))).statusCode, 200);
  });

  test('fail-next-save fails once and changes nothing', () async {
    final server = newServer();
    switches.failNextSave = true;
    final res = await server.handle('POST', Uri.parse('/notices/n_001/read'));
    expect(res.statusCode, 503);

    final n1 = (await getNotices(server)).firstWhere((n) => n['id'] == 'n_001');
    expect(n1['is_read'], isFalse);
    expect(store.load(), isEmpty);

    final retry = await server.handle('POST', Uri.parse('/notices/n_001/read'));
    expect(retry.statusCode, 200);
  });

  test('empty switch returns an empty list', () async {
    switches.empty = true;
    expect(await getNotices(newServer()), isEmpty);
  });

  test('unknown id and unknown route return 404', () async {
    final server = newServer();
    expect(
      (await server.handle('POST', Uri.parse('/notices/nope/read'))).statusCode,
      404,
    );
    expect((await server.handle('GET', Uri.parse('/other'))).statusCode, 404);
  });

  test('a corrupt saved value is ignored', () async {
    SharedPreferences.setMockInitialValues({
      'notices.read_flags.v1': 'not json',
    });
    store = ReadStateStore(await SharedPreferences.getInstance());
    expect(store.load(), isEmpty);
    expect(await getNotices(newServer()), hasLength(12));
  });
}
