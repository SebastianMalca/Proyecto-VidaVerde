import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/sensor.dart';

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.status,
    this.showDot = true,
    this.fontSize = 8.5,
  });

  final SensorStatus status;
  final bool showDot;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: status.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: status.dot,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            status.label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: status.foreground,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class SoftDot extends StatelessWidget {
  const SoftDot({super.key, required this.status, this.size = 8});

  final SensorStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: status.dot,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: status.dot.withOpacity(0.14),
            blurRadius: 0,
            spreadRadius: 3,
          ),
        ],
      ),
    );
  }
}
