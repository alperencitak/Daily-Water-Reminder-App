import 'dart:math';

import 'models.dart';

/// How much would be on schedule at [now]: the goal spread evenly over the
/// waking hours, with the last hour before bed left free.
int paceNow(DayLog day, AppSettings settings, DateTime now) =>
    (day.goalMl * paceShare(settings, now)).round();

double paceShare(AppSettings settings, DateTime at) {
  final span = max(60, settings.activeMinutes - 60);
  final passed = at.hour * 60 + at.minute - settings.wakeMinutes;
  return (passed / span).clamp(0.0, 1.0);
}

/// How far behind schedule the day is, as a share of its goal; 0 when it isn't.
double lagNow(DayLog day, AppSettings settings, DateTime now) =>
    day.goalMet || day.goalMl == 0
    ? 0
    : max(0, paceNow(day, settings, now) - day.totalMl) / day.goalMl;

/// From here on Bob starts to worry.
const worryingLag = 0.22;
