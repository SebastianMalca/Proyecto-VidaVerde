import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/sensor.dart';

class SensorIcon extends StatelessWidget {
  const SensorIcon({
    super.key,
    required this.kind,
    this.size = 35,
    this.iconSize = 18,
    this.radius = 12,
  });

  final SensorKind kind;
  final double size;
  final double iconSize;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: kind.soft,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(kind.icon, size: iconSize, color: kind.accent),
    );
  }
}

class TintedIcon extends StatelessWidget {
  const TintedIcon({
    super.key,
    required this.icon,
    required this.color,
    required this.background,
    this.size = 34,
    this.iconSize = 17,
    this.radius = 11,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final double size;
  final double iconSize;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(icon, size: iconSize, color: color),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 43});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(size * 0.35),
        boxShadow: const [
          BoxShadow(
            color: Color(0x401C6245),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Icon(
        Icons.eco_rounded,
        color: const Color(0xFFC9F5DC),
        size: size * 0.52,
      ),
    );
  }
}
