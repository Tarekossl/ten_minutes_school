import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ten_minutes_school/core/l10n/app_locales.dart';
import 'package:ten_minutes_school/core/storage/shared_preferences_provider.dart';
import 'package:ten_minutes_school/core/theme/app_theme.dart';
import 'package:ten_minutes_school/features/notices/domain/failures/notice_failure.dart';
import 'package:ten_minutes_school/features/notices/presentation/notices_screen.dart';
import 'package:ten_minutes_school/features/notices/presentation/providers/notice_repository_provider.dart';
import 'package:ten_minutes_school/features/notices/presentation/providers/notices_controller.dart';
import 'package:ten_minutes_school/features/notices/presentation/widgets/notice_skeleton_list.dart';

import 'fake_notice_repository.dart';

/// Renders the real screen, with real translations, over a fake repository.
void main() {
  late FakeNoticeRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    // rootBundle caches asset futures. A future cached in an earlier test's
    // fake-async zone never completes in the next test, so clear the cache.
    rootBundle.clear();
    await EasyLocalization.ensureInitialized();
    repo = FakeNoticeRepository([
      testNotice('a'),
      testNotice('b'),
      testNotice('c', isRead: true),
    ]);
  });

  Future<void> pumpUntil(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 50 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    // A few more frames, so the fake fetch finishes too.
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    ThemeData? theme,
    Locale locale = AppLocales.english,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppLocales.supported,
        fallbackLocale: AppLocales.english,
        startLocale: locale,
        saveLocale: false,
        path: AppLocales.path,
        child: ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            noticeRepositoryProvider.overrideWithValue(repo),
          ],
          child: Builder(
            builder: (context) => MaterialApp(
              theme: theme ?? AppTheme.light(),
              localizationsDelegates: AppLocales.delegates(context),
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              home: const NoticesScreen(),
            ),
          ),
        ),
      ),
    );
    // Translations load from assets with real async work, and the skeleton
    // pulses forever, so pumpAndSettle cannot be used. Pump until the first
    // translated text appears instead.
    await pumpUntil(tester, find.byType(AppBar));
    await pumpUntil(
      tester,
      find.text(locale == AppLocales.bangla ? 'নোটিশ' : 'Notices'),
    );
  }

  testWidgets('shows the list, chips and unread badge', (tester) async {
    await pumpScreen(tester);
    expect(find.text('Notices'), findsOneWidget);
    expect(find.text('Title a'), findsOneWidget);
    expect(find.text('Mark all read'), findsOneWidget);
    expect(find.text('New'), findsNWidgets(2));
    expect(find.text('2'), findsOneWidget); // Unread badge.
    expect(find.text('Unread'), findsOneWidget);
  });

  testWidgets('opening a notice expands it and counts down', (tester) async {
    await pumpScreen(tester);
    await tester.tap(find.text('Title a'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Body a'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('a failed save rolls back with a Retry snackbar', (tester) async {
    await pumpScreen(tester);
    repo.nextSaveError = const ServerFailure();
    await tester.tap(find.text('Title a'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(find.text('RETRY'), findsOneWidget);
    expect(find.text('New'), findsNWidgets(2));
    expect(find.text('Body a'), findsNothing); // Collapsed again.
  });

  testWidgets('Unread filter shows "all caught up" after mark all read', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.tap(find.text('Unread'));
    await tester.pump();
    await tester.tap(find.text('Mark all read'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('a failed first load shows the error state', (tester) async {
    repo.nextFetchError = const NetworkFailure();
    await pumpScreen(tester);
    expect(find.text("Couldn't load notices"), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await pumpUntil(tester, find.text('Title a'));
    expect(find.text('Title a'), findsOneWidget);
  });

  testWidgets('an empty list shows the empty state', (tester) async {
    repo.notices = [];
    await pumpScreen(tester);
    expect(find.text('No notices yet'), findsOneWidget);
  });

  testWidgets('"Reload from scratch" in settings reloads the list', (
    tester,
  ) async {
    // A phone-sized screen, so the whole settings sheet fits.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    await pumpScreen(tester);
    final before = repo.fetchCalls;

    await tester.tap(find.byTooltip('Settings'));
    await pumpUntil(tester, find.text('Reload from scratch'));
    // Let the sheet finish sliding in before tapping its button.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Reload from scratch'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(repo.fetchCalls, before + 1);
  });

  testWidgets('a reload from scratch that fails replaces the list with the '
      'error state', (tester) async {
    await pumpScreen(tester);
    expect(find.text('Title a'), findsOneWidget);

    // Regression: Riverpod 3 keeps the previous value on loading/error, and
    // the screen used to keep showing the old list.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(NoticesScreen)),
    );
    repo
      ..nextFetchError = const NetworkFailure()
      ..fetchGate = Completer();
    final reload = container.read(noticesControllerProvider.notifier).retry();
    await tester.pump();
    expect(find.byType(NoticeSkeletonList), findsOneWidget);
    expect(find.text('Title a'), findsNothing);

    repo.fetchGate!.complete();
    await tester.runAsync(() => reload);
    await tester.pump();
    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.text('Title a'), findsNothing);
    expect(find.text('Mark all read'), findsNothing);

    repo.fetchGate = Completer();
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(NoticeSkeletonList), findsOneWidget);
    repo.fetchGate!.complete();
    await pumpUntil(tester, find.text('Title a'));
    expect(find.text('Title a'), findsOneWidget);
  });

  testWidgets('switching language at runtime updates every label', (
    tester,
  ) async {
    await pumpScreen(tester);
    expect(find.text('Mark all read'), findsOneWidget);

    // Regression: const widgets that used context-free `.tr()` kept the old
    // language after a switch.
    await tester
        .element(find.byType(NoticesScreen))
        .setLocale(AppLocales.bangla);
    await pumpUntil(tester, find.text('সব পড়া হয়েছে'));

    expect(find.text('সব পড়া হয়েছে'), findsOneWidget); // Mark all read.
    expect(find.text('না-পড়া'), findsOneWidget); // Unread chip.
    expect(find.text('Mark all read'), findsNothing);
    expect(find.text('Unread'), findsNothing);
  });

  testWidgets('renders in Bangla and dark mode', (tester) async {
    await pumpScreen(tester, theme: AppTheme.dark(), locale: AppLocales.bangla);
    expect(find.text('নোটিশ'), findsOneWidget);
    expect(find.text('শিরোনাম a'), findsOneWidget);
    expect(find.text('২'), findsOneWidget); // Badge in Bangla digits.
  });
}
