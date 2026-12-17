import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../models/sensor.dart';
import 'chart_helpers.dart';

class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.points,
    required this.color,
    this.height = 34,
  });

  final List<SensorPoint> points;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) {
      return SizedBox(height: height);
    }
    final recent = points.length > 80
        ? points.sublist(points.length - 80)
        : points;
    final data = downsampleHistory(recent, maxPoints: 36);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparklinePainter(points: data, color: color),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.points, required this.color});

  final List<SensorPoint> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2 || size.width <= 0) return;

    const padding = 3.0;
    var min = points.first.value;
    var max = points.first.value;
    for (final point in points) {
      if (point.value < min) min = point.value;
      if (point.value > max) max = point.value;
    }
    final span = (max - min) < 0.0001 ? 1.0 : max - min;

    final coordinates = <Offset>[
      for (var i = 0; i < points.length; i++)
        Offset(
          padding + (i / (points.length - 1)) * (size.width - padding * 2),
          size.height -
              padding -
              ((points[i].value - min) / span) * (size.height - padding * 2),
        ),
    ];

    final line = buildSmoothPath(coordinates);
    final area = Path.from(line)
      ..lineTo(size.width - padding, size.height)
      ..lineTo(padding, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withOpacity(0.26), color.withOpacity(0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(area, fillPaint);
    canvas.drawPath(line, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) => true;
}
