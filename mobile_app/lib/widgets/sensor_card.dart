import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/sensor.dart';
import 'sensor_icon.dart';
import 'sparkline.dart';
import 'status_pill.dart';

class SensorGroup {
  const SensorGroup({
    required this.id,
    required this.name,
    required this.kinds,
    required this.icon,
    required this.accent,
    required this.soft,
  });

  final String id;
  final String name;
  final List<SensorKind> kinds;
  final IconData icon;
  final Color accent;
  final Color soft;
}

const dashboardGroups = <SensorGroup>[
  SensorGroup(
    id: 'ph',
    name: 'pH del agua',
    kinds: [SensorKind.ph],
    icon: Icons.water_drop_outlined,
    accent: AppColors.teal,
    soft: Color(0xFFE2F4EC),
  ),
  SensorGroup(
    id: 'dht',
    name: 'Clima del cultivo',
    kinds: [SensorKind.temperature, SensorKind.humidity],
    icon: Icons.thermostat_rounded,
    accent: AppColors.coral,
    soft: AppColors.coralSoft,
  ),
  SensorGroup(
    id: 'tds',
    name: 'Sólidos disueltos',
    kinds: [SensorKind.tds],
    icon: Icons.science_outlined,
    accent: AppColors.amber,
    soft: AppColors.amberSoft,
  ),
  SensorGroup(
    id: 'level',
    name: 'Nivel del tanque',
    kinds: [SensorKind.waterDistance],
    icon: Icons.speed_rounded,
    accent: AppColors.blue,
    soft: AppColors.blueSoft,
  ),
];

class SensorCard extends StatelessWidget {
  const SensorCard({
    super.key,
    required this.group,
    required this.snapshot,
    required this.onTap,
  });

  final SensorGroup group;
  final SystemSnapshot snapshot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = snapshot.statusForKinds(group.kinds);
    final primary = group.kinds.first;

    return Container(
      height: 182,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: AppColors.line),
        boxShadow: AppColors.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(23),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 15, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    TintedIcon(
                      icon: group.icon,
                      color: group.accent,
                      background: group.soft,
                      size: 35,
                      iconSize: 18,
                      radius: 12,
                    ),
                    const Spacer(),
                    StatusPill(status: status),
                  ],
                ),
                const SizedBox(height: 11),
                Text(
                  group.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 3),
                _ValueBlock(group: group, snapshot: snapshot),
                const SizedBox(height: 3),
                Text(
                  _rangeLabel(group),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.mutedLight,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 34,
                  child: Sparkline(
                    points: snapshot.historyOf(primary),
                    color: group.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _rangeLabel(SensorGroup group) {
    if (group.id == 'dht') {
      return 'Ideal 22 – 28 °C · 50 – 70 %';
    }
    if (group.id == 'level') {
      final value = snapshot.valueOf(SensorKind.waterDistance);
      if (value == null) return 'Ideal ${SensorKind.waterDistance.idealLabel}';
      final percentage =
          ((40 - value) / 40 * 100).clamp(0.0, 100.0).round();
      return '$percentage % del tanque · ideal 10 – 30 cm';
    }
    return 'Ideal ${group.kinds.first.idealLabel}';
  }
}

class _ValueBlock extends StatelessWidget {
  const _ValueBlock({required this.group, required this.snapshot});

  final SensorGroup group;
  final SystemSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    if (group.id == 'dht') {
      final temperature = snapshot.readingOf(SensorKind.temperature);
      final humidity = snapshot.readingOf(SensorKind.humidity);
      return SizedBox(
        height: 38,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: _DualValue(
                value: formatValue(temperature?.value, SensorKind.temperature),
                unit: '°C',
                label: 'TEMP.',
              ),
            ),
            Container(
              width: 1,
              height: 31,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              color: AppColors.line,
            ),
            Expanded(
              child: _DualValue(
                value: formatValue(humidity?.value, SensorKind.humidity),
                unit: '%',
                label: 'HUMEDAD',
              ),
            ),
          ],
        ),
      );
    }

    final kind = group.kinds.first;
    final reading = snapshot.readingOf(kind);
    return SizedBox(
      height: 38,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            formatValue(reading?.value, kind),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.3,
              color: AppColors.ink,
              height: 1,
            ),
          ),
          const SizedBox(width: 3),
          Text(
            kind.unit,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }

  String formatValue(double? value, SensorKind kind) =>
      value == null ? '--' : kind.format(value);
}

class _DualValue extends StatelessWidget {
  const _DualValue({
    required this.value,
    required this.unit,
    required this.label,
  });

  final String value;
  final String unit;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.bottomLeft,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.1,
                  color: AppColors.ink,
                  height: 1,
                ),
              ),
              const SizedBox(width: 1),
              Text(
                unit,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.45,
            color: AppColors.mutedLight,
          ),
        ),
      ],
    );
  }
}
