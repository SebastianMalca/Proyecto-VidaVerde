import 'package:intl/intl.dart';

import '../models/sensor.dart';
import 'chart_period.dart';

String formatSensorValue(SensorKind kind, double? value) {
  if (value == null) return '--';
  return kind.format(value);
}

String formatNumber(double value, {int decimals = 0}) =>
    value.toStringAsFixed(decimals).replaceAll('.', ',');

String clockLabel(DateTime time) => DateFormat('HH:mm', 'es').format(time);

String shortDateLabel(DateTime time) =>
    DateFormat('d MMM', 'es').format(time).replaceAll('.', '');

String fullDateLabel(DateTime time) =>
    DateFormat("d 'de' MMMM", 'es').format(time);

String timeAgo(DateTime? time) {
  if (time == null || time.millisecondsSinceEpoch == 0) {
    return 'sin conexión';
  }

  var difference = DateTime.now().difference(time);
  if (difference.isNegative) difference = Duration.zero;

  final seconds = difference.inSeconds;
  if (seconds < 5) return 'ahora';
  if (seconds < 60) return 'hace $seconds s';
  final minutes = difference.inMinutes;
  if (minutes < 60) return 'hace $minutes min';
  final hours = difference.inHours;
  if (hours < 24) return 'hace $hours h';
  final days = difference.inDays;
  if (days == 1) return 'hace 1 día';
  return 'hace $days días';
}

String axisLabel(ChartPeriod period, DateTime time) {
  return switch (period) {
    ChartPeriod.day => clockLabel(time),
    ChartPeriod.week || ChartPeriod.month => shortDateLabel(time),
  };
}

List<SensorPoint> filterHistory(
  List<SensorPoint> points,
  ChartPeriod period, {
  DateTime? now,
}) {
  final cutoff = (now ?? DateTime.now()).subtract(period.span);
  return points.where((point) => !point.time.isBefore(cutoff)).toList();
}

List<SensorPoint> downsampleHistory(
  List<SensorPoint> points, {
  int maxPoints = 80,
}) {
  if (points.length <= maxPoints) return points;
  final result = <SensorPoint>[];
  final step = (points.length - 1) / (maxPoints - 1);
  for (var i = 0; i < maxPoints; i++) {
    result.add(points[(i * step).round()]);
  }
  return result;
}

class HistoryStats {
  const HistoryStats({
    required this.min,
    required this.max,
    required this.average,
  });

  final double min;
  final double max;
  final double average;

  factory HistoryStats.fromPoints(List<SensorPoint> points, double fallback) {
    if (points.isEmpty) {
      return HistoryStats(min: fallback, max: fallback, average: fallback);
    }
    var min = points.first.value;
    var max = points.first.value;
    var total = 0.0;
    for (final point in points) {
      if (point.value < min) min = point.value;
      if (point.value > max) max = point.value;
      total += point.value;
    }
    return HistoryStats(
      min: min,
      max: max,
      average: total / points.length,
    );
  }
}

int trendDeltaPercent(double current, double previous) {
  if (previous == 0) return 0;
  return ((current - previous) / previous * 100).round();
}
