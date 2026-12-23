import 'package:equatable/equatable.dart';

/// How long the phone was up during one local calendar day.
class DayUptime extends Equatable {
  const DayUptime({required this.day, required this.up, required this.span});

  /// Local midnight that starts the day.
  final DateTime day;

  /// The part of the day the phone was up (0 before the boot).
  final Duration up;

  /// The length of the day: 24 h, or 23 / 25 h when the clock changes.
  final Duration span;

  /// 0..1 of the day.
  double get fraction => span == Duration.zero
      ? 0
      : (up.inMicroseconds / span.inMicroseconds).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [day, up, span];
}

/// The uptime of each of the last [days] local days, oldest first and ending
/// with the day of [now]. The phone booted at `now - uptime` and has been up
/// since, so each day gets the overlap of that span with the day; days before
/// the boot get none. Day edges are built from the calendar (not by adding 24
/// hours), so a daylight-saving change gives a 23 or 25 hour day.
List<DayUptime> weeklyUptime({
  required DateTime now,
  required Duration uptime,
  int days = 7,
}) {
  final boot = now.subtract(uptime);
  return [
    for (var back = days - 1; back >= 0; back--)
      _dayOverlap(DateTime(now.year, now.month, now.day - back), now, boot),
  ];
}

DayUptime _dayOverlap(DateTime start, DateTime now, DateTime boot) {
  final end = DateTime(start.year, start.month, start.day + 1);
  final from = boot.isAfter(start) ? boot : start;
  final to = now.isBefore(end) ? now : end;
  final up = to.isAfter(from) ? to.difference(from) : Duration.zero;
  return DayUptime(day: start, up: up, span: end.difference(start));
}
