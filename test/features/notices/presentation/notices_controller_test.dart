import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ten_minutes_school/features/notices/domain/entities/notice_filter.dart';
import 'package:ten_minutes_school/features/notices/domain/failures/notice_failure.dart';
import 'package:ten_minutes_school/features/notices/presentation/providers/notice_messages.dart';
import 'package:ten_minutes_school/features/notices/presentation/providers/notice_repository_provider.dart';
import 'package:ten_minutes_school/features/notices/presentation/providers/notices_controller.dart';
import 'package:ten_minutes_school/features/notices/presentation/providers/notices_view_providers.dart';

import 'fake_notice_repository.dart';

void main() {
  late FakeNoticeRepository repo;
  late ProviderContainer container;
  late List<NoticeMessage> messages;

  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);
  int unread() => container.read(unreadCountProvider);
  bool isRead(String id) => container
      .read(noticesControllerProvider)
      .value!
      .notices
      .firstWhere((n) => n.id == id)
      .isRead;

  setUp(() async {
    repo = FakeNoticeRepository([
      testNotice('a'),
      testNotice('b'),
      testNotice('c', isRead: true),
    ]);
    container = ProviderContainer.test(
      overrides: [noticeRepositoryProvider.overrideWithValue(repo)],
    );
    messages = [];
    container.listen(noticeMessagesProvider, (_, m) {
      if (m != null) messages.add(m);
    });
    container.listen(unreadCountProvider, (_, _) {});
    await container.read(noticesControllerProvider.future);
  });

  group('mark as read on open', () {
    test('updates at once, before the save finishes', () async {
      repo.saveGate = Completer();
      final save = controller().markRead('a');

      expect(isRead('a'), isTrue);
      expect(unread(), 1);

      repo.saveGate!.complete();
      await save;
      expect(isRead('a'), isTrue);
      expect(messages, isEmpty);
    });

    test('a failed save rolls back and asks for a Retry snackbar', () async {
      repo.nextSaveError = const ServerFailure();
      await controller().markRead('a');

      expect(isRead('a'), isFalse);
      expect(unread(), 2);
      expect(messages.single, isA<MarkReadFailed>());
      expect((messages.single as MarkReadFailed).id, 'a');
    });

    test('Retry after a failure saves again', () async {
      repo.nextSaveError = const NetworkFailure();
      await controller().markRead('a');
      await controller().setRead('a', read: true);
      expect(isRead('a'), isTrue);
      expect(repo.calls, ['read:a', 'read:a']);
    });

    test('a double tap sends only one save', () async {
      repo.saveGate = Completer();
      final first = controller().markRead('a');
      final second = controller().markRead('a');
      repo.saveGate!.complete();
      await Future.wait([first, second]);
      expect(repo.calls, ['read:a']);
    });

    test('opening a notice that is already read sends nothing', () async {
      await controller().markRead('c');
      expect(repo.calls, isEmpty);
    });
  });

  group('mark all read', () {
    test('updates at once and is saved', () async {
      repo.saveGate = Completer();
      final op = controller().markAllRead();
      expect(unread(), 0);
      repo.saveGate!.complete();
      await op;
      expect(unread(), 0);
      expect(repo.calls, ['read-all']);
    });

    test('a failure rolls back only the notices it changed', () async {
      repo.nextSaveError = const ServerFailure();
      await controller().markAllRead();
      expect(isRead('a'), isFalse);
      expect(isRead('b'), isFalse);
      expect(isRead('c'), isTrue);
      expect(messages.single, isA<MarkAllReadFailed>());
    });

    test('a double tap sends only one save', () async {
      repo.saveGate = Completer();
      final first = controller().markAllRead();
      final second = controller().markAllRead();
      repo.saveGate!.complete();
      await Future.wait([first, second]);
      expect(repo.calls, ['read-all']);
    });

    test('waits for a single save that is already running', () async {
      repo.saveGate = Completer();
      final single = controller().markRead('a');
      final all = controller().markAllRead();
      repo.saveGate!.complete();
      await Future.wait([single, all]);
      expect(repo.calls, ['read:a', 'read-all']);
      expect(unread(), 0);
    });
  });

  group('swipe', () {
    test('toggles, offers Undo, and Undo reverts', () async {
      await controller().toggleRead('c');
      expect(isRead('c'), isFalse);
      expect(messages.single, isA<MarkedUnread>());

      await controller().setRead('c', read: true);
      expect(isRead('c'), isTrue);
      expect(repo.calls, ['unread:c', 'read:c']);
    });

    test('a failed unread rolls back to read', () async {
      repo.nextSaveError = const ServerFailure();
      await controller().toggleRead('c');
      expect(isRead('c'), isTrue);
      expect(messages.last, isA<MarkUnreadFailed>());
    });
  });

  group('loading', () {
    test('a failed refresh keeps the list and asks for a snackbar', () async {
      repo.nextFetchError = const NetworkFailure();
      await controller().refresh();
      expect(container.read(noticesControllerProvider).value, isNotNull);
      expect(messages.single, isA<RefreshFailed>());
    });

    test('retry after a failed first load shows the data', () async {
      repo.nextFetchError = const NetworkFailure();
      await controller().retry();
      expect(container.read(noticesControllerProvider).hasError, isTrue);

      await controller().retry();
      expect(container.read(noticesControllerProvider).value, isNotNull);
    });

    test('a refresh keeps a change whose save is still running', () async {
      repo.saveGate = Completer();
      final save = controller().markRead('a');
      await controller().refresh(); // The server still says "a" is unread.
      expect(isRead('a'), isTrue);
      repo.saveGate!.complete();
      await save;
    });
  });

  group('visible notices', () {
    List<String> visible() =>
        container.read(visibleNoticesProvider).map((n) => n.id).toList();

    test('the Unread filter hides read notices', () {
      container
          .read(selectedFilterProvider.notifier)
          .select(NoticeFilter.unread);
      expect(visible(), ['a', 'b']);
    });

    test(
      'the open notice stays visible under Unread after it is read',
      () async {
        container
            .read(selectedFilterProvider.notifier)
            .select(NoticeFilter.unread);
        container.read(expandedNoticeProvider.notifier).toggle('a');
        await controller().markRead('a');
        expect(visible(), ['a', 'b']);

        container.read(expandedNoticeProvider.notifier).collapse();
        expect(visible(), ['b']);
      },
    );
  });
}
