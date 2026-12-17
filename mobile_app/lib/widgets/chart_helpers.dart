import 'package:flutter/material.dart';

Path buildSmoothPath(List<Offset> points) {
  final path = Path();
  if (points.isEmpty) return path;
  path.moveTo(points.first.dx, points.first.dy);
  if (points.length == 1) return path;

  for (var i = 0; i < points.length - 1; i++) {
    final p0 = i == 0 ? points[i] : points[i - 1];
    final p1 = points[i];
    final p2 = points[i + 1];
    final p3 = i + 2 < points.length ? points[i + 2] : p2;

    final c1x = p1.dx + (p2.dx - p0.dx) / 6;
    final c1y = p1.dy + (p2.dy - p0.dy) / 6;
    final c2x = p2.dx - (p3.dx - p1.dx) / 6;
    final c2y = p2.dy - (p3.dy - p1.dy) / 6;

    path.cubicTo(c1x, c1y, c2x, c2y, p2.dx, p2.dy);
  }
  return path;
}

void drawDashedLine(
  Canvas canvas,
  Offset start,
  Offset end,
  Paint paint, {
  double dash = 3,
  double gap = 4,
}) {
  final distance = (end - start).distance;
  if (distance <= 0) return;
  final direction = (end - start) / distance;
  var travelled = 0.0;
  while (travelled < distance) {
    final segmentEnd = (travelled + dash).clamp(0.0, distance).toDouble();
    canvas.drawLine(
      start + direction * travelled,
      start + direction * segmentEnd,
      paint,
    );
    travelled += dash + gap;
  }
}

void paintText(
  Canvas canvas,
  String text,
  Offset offset, {
  required TextStyle style,
  double? maxWidth,
  TextAlign align = TextAlign.left,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textAlign: align,
    maxLines: 1,
  )..layout(maxWidth: maxWidth ?? double.infinity);
  painter.paint(canvas, offset);
}

const chartAxisStyle = TextStyle(
  fontSize: 7.5,
  fontWeight: FontWeight.w600,
  color: Color(0xFF9AAA9F),
);
