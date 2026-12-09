import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart' show BuildContext;

import '../../../../core/l10n/locale_keys.g.dart';

/// How long ago something happened, worked out before any text is made, so
/// the rules can be unit tested without translations.
sealed class RelativeTime {
  const RelativeTime();
}

final class JustNow extends RelativeTime {
  const JustNow();
}

final class MinutesAgo extends RelativeTime {
  const MinutesAgo(this.minutes);
  final int minutes;
}

final class HoursAgo extends RelativeTime {
  const HoursAgo(this.hours);
  final int hours;
}

final class Yesterday extends RelativeTime {
  const Yesterday();
}

/// Within the last week: shown as a weekday, such as "Mon".
final class Weekday extends RelativeTime {
  const Weekday(this.date);
  final DateTime date;
}

/// Older: shown as a short date, such as "Dec 1".
final class ShortDate extends RelativeTime {
  const ShortDate(this.date);
  final DateTime date;
}

/// The rules behind the wireframe's "2 h ago", "Yesterday", "Mon" and "Sun".
RelativeTime relativeTimeOf(DateTime at, DateTime now) {
  final diff = now.difference(at);
  if (diff.isNegative || diff.inMinutes < 1) return const JustNow();
  if (diff.inHours < 1) return MinutesAgo(diff.inMinutes);
  if (diff.inHours < 12) return HoursAgo(diff.inHours);

  final days = _calendarDaysBetween(at, now);
  if (days == 0) return HoursAgo(diff.inHours);
  if (days == 1) return const Yesterday();
  if (days < 7) return Weekday(at);
  return ShortDate(at);
}

int _calendarDaysBetween(DateTime a, DateTime b) {
  final dayA = DateTime(a.year, a.month, a.day);
  final dayB = DateTime(b.year, b.month, b.day);
  // Rounding absorbs the 23 h or 25 h days around DST changes.
  return (dayB.difference(dayA).inHours / 24).round();
}

/// Turns a [RelativeTime] into text, with Bangla digits and day names in
/// Bangla. Takes a [BuildContext] so the caller rebuilds when the language
/// changes.
String formatRelativeTime(BuildContext context, RelativeTime time) {
  final locale = context.locale.toString();
  String n(int value) => NumberFormat.decimalPattern(locale).format(value);
  return switch (time) {
    JustNow() => context.tr(LocaleKeys.time_just_now),
    MinutesAgo(:final minutes) => context.tr(
      LocaleKeys.time_minutes_ago,
      args: [n(minutes)],
    ),
    HoursAgo(:final hours) => context.tr(
      LocaleKeys.time_hours_ago,
      args: [n(hours)],
    ),
    Yesterday() => context.tr(LocaleKeys.time_yesterday),
    Weekday(:final date) => DateFormat.E(locale).format(date),
    ShortDate(:final date) => DateFormat.MMMd(locale).format(date),
  };
}

/// Formats a count in the locale's digits, such as "3" or "৩".
String formatCount(int value, String locale) =>
    NumberFormat.decimalPattern(locale).format(value);
