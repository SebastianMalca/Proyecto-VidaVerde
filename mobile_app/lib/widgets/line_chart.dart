import 'package:flutter/material.dart';

import '../core/chart_period.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/sensor.dart';
import 'chart_helpers.dart';

class SensorLineChart extends StatelessWidget {
  const SensorLineChart({
    super.key,
    required this.kind,
    required this.points,
    required this.period,
    this.height = 190,
  });

  final SensorKind kind;
  final List<SensorPoint> points;
  final ChartPeriod period;
  final double height;

  @override
  Widget build(BuildContext context) {
    final filtered = filterHistory(points, period);
    final data = downsampleHistory(filtered);
    if (data.length < 2) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 28),
            child: Text(
              'Aún recopilando lecturas de este sensor.\n'
              'El gráfico aparecerá cuando lleguen más datos.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                height: 1.5,
                color: AppColors.muted,
              ),
            ),
          ),
        ),
      );
    }

    final labels = <String>[
      axisLabel(period, data.first.time),
      axisLabel(period, data[data.length ~/ 2].time),
      axisLabel(period, data.last.time),
    ];

    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _LineChartPainter(
          kind: kind,
          points: data,
          xLabels: labels,
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.kind,
    required this.points,
    required this.xLabels,
  });

  final SensorKind kind;
  final List<SensorPoint> points;
  final List<String> xLabels;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2 || size.width <= 0) return;

    const left = 37.0;
    const right = 11.0;
    const top = 13.0;
    const bottom = 23.0;
    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;
    if (chartWidth <= 0 || chartHeight <= 0) return;

    var low = points.first.value;
    var high = points.first.value;
    for (final point in points) {
      if (point.value < low) low = point.value;
      if (point.value > high) high = point.value;
    }

    final idealSpan = kind.idealMax - kind.idealMin;
    final padding = ((high - low) * 0.18)
        .clamp(idealSpan * 0.08, idealSpan)
        .toDouble();
    final yLow = low - padding < kind.displayMin
        ? low - padding
        : kind.displayMin;
    final yHigh = high + padding > kind.displayMax
        ? high + padding
        : kind.displayMax;
    final ySpan = (yHigh - yLow) < 0.0001 ? 1.0 : yHigh - yLow;

    double xAt(int index) => left + (index / (points.length - 1)) * chartWidth;
    double yAt(double value) =>
        top + chartHeight - ((value - yLow) / ySpan) * chartHeight;

    // Banda del rango ideal.
    final idealTop = yAt(kind.idealMax);
    final idealBottom = yAt(kind.idealMin);
    canvas.drawRect(
      Rect.fromLTRB(left, idealTop, left + chartWidth, idealBottom),
      Paint()..color = kind.accent.withOpacity(0.07),
    );

    // Grilla y etiquetas del eje Y.
    final gridPaint = Paint()
      ..color = const Color(0xFFEEF2EA)
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final value = yLow + (ySpan * i) / 3;
      final y = yAt(value);
      canvas.drawLine(
        Offset(left, y),
        Offset(left + chartWidth, y),
        gridPaint,
      );
      final label = TextPainter(
        text: TextSpan(
          text: _axisValue(value),
          style: chartAxisStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(left - 7 - label.width, y - label.height / 2));
    }

    // Umbrales del rango ideal.
    final thresholdPaint = Paint()
      ..color = kind.accent.withOpacity(0.35)
      ..strokeWidth = 0.8;
    drawDashedLine(
      canvas,
      Offset(left, idealTop),
      Offset(left + chartWidth, idealTop),
      thresholdPaint,
    );
    drawDashedLine(
      canvas,
      Offset(left, idealBottom),
      Offset(left + chartWidth, idealBottom),
      thresholdPaint,
    );

    final coordinates = <Offset>[
      for (var i = 0; i < points.length; i++)
        Offset(xAt(i), yAt(points[i].value)),
    ];
    final line = buildSmoothPath(coordinates);
    final area = Path.from(line)
      ..lineTo(left + chartWidth, top + chartHeight)
      ..lineTo(left, top + chartHeight)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          kind.accent.withOpacity(0.22),
          kind.accent.withOpacity(0.0),
        ],
      ).createShader(
        Rect.fromLTWH(left, top, chartWidth, chartHeight),
      );

    final linePaint = Paint()
      ..color = kind.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(area, fillPaint);
    canvas.drawPath(line, linePaint);

    final last = coordinates.last;
    canvas.drawCircle(
      last,
      4.2,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      last,
      4.2,
      Paint()
        ..color = kind.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    // Etiquetas del eje X.
    final positions = <double>[left, left + chartWidth / 2, left + chartWidth];
    for (var i = 0; i < xLabels.length; i++) {
      final painter = TextPainter(
        text: TextSpan(text: xLabels[i], style: chartAxisStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      var x = positions[i] - painter.width / 2;
      if (i == 0) x = left;
      if (i == xLabels.length - 1) x = left + chartWidth - painter.width;
      painter.paint(canvas, Offset(x, size.height - 6 - painter.height));
    }
  }

  String _axisValue(double value) {
    final decimals = switch (kind) {
      SensorKind.ph => 1,
      SensorKind.humidity || SensorKind.tds => 0,
      SensorKind.temperature || SensorKind.waterDistance => 1,
    };
    return value.toStringAsFixed(decimals).replaceAll('.', ',');
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) => true;
}
