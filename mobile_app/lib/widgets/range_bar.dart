import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/sensor.dart';

class SensorRangeBar extends StatelessWidget {
  const SensorRangeBar({
    super.key,
    required this.kind,
    required this.value,
  });

  final SensorKind kind;
  final double value;

  @override
  Widget build(BuildContext context) {
    final scale = kind.displayMax - kind.displayMin;
    final idealLeft =
        ((kind.idealMin - kind.displayMin) / scale).clamp(0.0, 1.0).toDouble();
    final idealRight =
        ((kind.idealMax - kind.displayMin) / scale).clamp(0.0, 1.0).toDouble();
    final marker =
        ((value - kind.displayMin) / scale).clamp(0.02, 0.98).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${kind.formatRangeValue(kind.displayMin)} ${kind.unit}',
              style: const TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w700,
                color: AppColors.mutedLight,
              ),
            ),
            Text(
              '${kind.formatRangeValue(kind.displayMax)} ${kind.unit}',
              style: const TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w700,
                color: AppColors.mutedLight,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 14,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 3,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFF3E2DD),
                            Color(0xFFEEF0E8),
                            Color(0xFFD8F0E3),
                            Color(0xFFEEF0E8),
                            Color(0xFFF3E2DD),
                          ],
                          stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: width * idealLeft,
                    width: width * (idealRight - idealLeft),
                    top: 3,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.teal.withOpacity(0.30),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  Positioned(
                    left: (width * marker) - 7,
                    top: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.green700, width: 3),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x3314251C),
                            blurRadius: 5,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Fuera de rango',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 7.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedLight,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Ideal ${kind.idealLabel}',
                style: const TextStyle(
                  fontSize: 7.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.tealDark,
                ),
              ),
            ),
            const Expanded(
              child: Text(
                'Fuera de rango',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: 7.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedLight,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ChartStats extends StatelessWidget {
  const ChartStats({
    super.key,
    required this.kind,
    required this.stats,
  });

  final SensorKind kind;
  final HistoryStats stats;

  @override
  Widget build(BuildContext context) {
    final values = [
      ('Mínimo', stats.min),
      ('Promedio', stats.average),
      ('Máximo', stats.max),
    ];
    return Container(
      padding: const EdgeInsets.only(top: 12),
      margin: const EdgeInsets.only(top: 5),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          for (final item in values)
            Expanded(
              child: Column(
                children: [
                  Text(
                    item.$1.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 7.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                      color: AppColors.mutedLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${kind.format(item.$2)} ${kind.unit}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
