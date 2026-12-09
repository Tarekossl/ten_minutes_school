import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ten_minutes_school/features/notices/presentation/formatting/relative_time.dart';

void main() {
  // Wednesday 9 Dec 2026, 12:00.
  final now = DateTime(2026, 12, 9, 12);

  RelativeTime ago(Duration d) => relativeTimeOf(now.subtract(d), now);

  test('under a minute is "just now", future dates too', () {
    expect(ago(const Duration(seconds: 30)), isA<JustNow>());
    expect(
      relativeTimeOf(now.add(const Duration(hours: 1)), now),
      isA<JustNow>(),
    );
  });

  test('minutes, then hours', () {
    expect((ago(const Duration(minutes: 5)) as MinutesAgo).minutes, 5);
    expect((ago(const Duration(hours: 2, minutes: 15)) as HoursAgo).hours, 2);
  });

  test('matches the wireframe: yesterday, then weekday names', () {
    expect(
      relativeTimeOf(DateTime(2026, 12, 8, 20, 30), now),
      isA<Yesterday>(),
    );
    final mon = relativeTimeOf(DateTime(2026, 12, 7, 11, 59), now);
    expect(mon, isA<Weekday>());
    final sun = relativeTimeOf(DateTime(2026, 12, 6, 10), now);
    expect(sun, isA<Weekday>());
  });

  test('a week or more is a short date', () {
    expect(relativeTimeOf(DateTime(2026, 12, 1), now), isA<ShortDate>());
  });

  test('counts use Bangla digits in Bangla', () async {
    await initializeDateFormatting('bn');
    expect(formatCount(3, 'en'), '3');
    expect(formatCount(3, 'bn'), '৩');
  });
}
