/// How far back a dashboard chart looks; `bucket` is the averaging window
/// for long spans (`null` plots raw samples).
enum DashboardPeriod {
  oneMinute(Duration(minutes: 1), null),
  fiveMinutes(Duration(minutes: 5), null),
  thirtyMinutes(Duration(minutes: 30), Duration(seconds: 15)),
  oneHour(Duration(hours: 1), Duration(seconds: 30));

  const DashboardPeriod(this.span, this.bucket);

  final Duration span;
  final Duration? bucket;
}
