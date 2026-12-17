enum ChartPeriod {
  day,
  week,
  month;

  String get label => switch (this) {
        ChartPeriod.day => '24 h',
        ChartPeriod.week => '7 días',
        ChartPeriod.month => '30 días',
      };

  String get compactLabel => switch (this) {
        ChartPeriod.day => '24 h',
        ChartPeriod.week => '7 d',
        ChartPeriod.month => '30 d',
      };

  Duration get span => switch (this) {
        ChartPeriod.day => const Duration(hours: 24),
        ChartPeriod.week => const Duration(days: 7),
        ChartPeriod.month => const Duration(days: 30),
      };
}
