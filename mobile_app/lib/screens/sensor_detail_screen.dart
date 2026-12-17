import 'package:flutter/material.dart';

import '../core/chart_period.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/sensor.dart';
import '../state/app_scope.dart';
import '../widgets/app_card.dart';
import '../widgets/line_chart.dart';
import '../widgets/period_selector.dart';
import '../widgets/range_bar.dart';
import '../widgets/round_icon_button.dart';
import '../widgets/sensor_icon.dart';
import '../widgets/status_pill.dart';

class SensorDetailScreen extends StatefulWidget {
  const SensorDetailScreen({super.key, required this.initialKind});

  final SensorKind initialKind;

  @override
  State<SensorDetailScreen> createState() => _SensorDetailScreenState();
}

class _SensorDetailScreenState extends State<SensorDetailScreen> {
  late SensorKind _kind;
  ChartPeriod _period = ChartPeriod.day;

  @override
  void initState() {
    super.initState();
    _kind = widget.initialKind;
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final snapshot = app.snapshot;
    final reading = snapshot.readingOf(_kind);
    final status = snapshot.statusOf(_kind);
    final history = snapshot.historyOf(_kind);
    final filtered = filterHistory(history, _period);
    final stats = HistoryStats.fromPoints(
      filtered,
      reading?.value ?? 0,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _DetailHeader(
              kind: _kind,
              onBack: () => Navigator.of(context).pop(),
              onInfo: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${_kind.device} · ${_kind.metric}'),
                  ),
                );
              },
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 36),
                children: [
                  _DetailHero(
                    kind: _kind,
                    reading: reading,
                    status: status,
                    history: history,
                    onKindChanged: (kind) => setState(() => _kind = kind),
                  ),
                  const SizedBox(height: 14),
                  AppCard(
                    padding: const EdgeInsets.fromLTRB(15, 15, 15, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'TENDENCIA',
                                    style: TextStyle(
                                      fontSize: 7.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.9,
                                      color: AppColors.mutedLight,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Últimas lecturas',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.3,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PeriodSelector(
                              selected: _period,
                              compact: true,
                              onChanged: (period) =>
                                  setState(() => _period = period),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SensorLineChart(
                          kind: _kind,
                          points: history,
                          period: _period,
                          height: 184,
                        ),
                        ChartStats(kind: _kind, stats: stats),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'RANGO IDEAL',
                                    style: TextStyle(
                                      fontSize: 7.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.9,
                                      color: AppColors.mutedLight,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _kind.idealLabel,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.3,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            StatusPill(status: status),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SensorRangeBar(
                          kind: _kind,
                          value: reading?.value ?? _kind.idealMin,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _PlacementCard(kind: _kind),
                  const SizedBox(height: 14),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'BUENAS PRÁCTICAS',
                          style: TextStyle(
                            fontSize: 7.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                            color: AppColors.mutedLight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Cuidado del sensor',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (final tip in _kind.tips) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 1),
                                child: Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 13,
                                  color: AppColors.tealDark,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  tip,
                                  style: const TextStyle(
                                    fontSize: 9.2,
                                    height: 1.5,
                                    color: AppColors.inkSoft,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _RecentReadingsCard(
                    kind: _kind,
                    reading: reading,
                    history: history,
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Lecturas en vivo · Firebase Realtime Database',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 8.5,
                      color: AppColors.mutedLight,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({
    required this.kind,
    required this.onBack,
    required this.onInfo,
  });

  final SensorKind kind;
  final VoidCallback onBack;
  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
      child: Row(
        children: [
          RoundIconButton(
            icon: Icons.arrow_back_rounded,
            onTap: onBack,
            tooltip: 'Volver',
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  '${kind.device} · ${kind.metric}'.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: AppColors.mutedLight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  kind.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
          RoundIconButton(
            icon: Icons.info_outline_rounded,
            onTap: onInfo,
            tooltip: 'Información',
          ),
        ],
      ),
    );
  }
}

class _DetailHero extends StatelessWidget {
  const _DetailHero({
    required this.kind,
    required this.reading,
    required this.status,
    required this.history,
    required this.onKindChanged,
  });

  final SensorKind kind;
  final SensorReading? reading;
  final SensorStatus status;
  final List<SensorPoint> history;
  final ValueChanged<SensorKind> onKindChanged;

  @override
  Widget build(BuildContext context) {
    final showTabs =
        kind == SensorKind.temperature || kind == SensorKind.humidity;

    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kind.soft, AppColors.surface],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.line),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TintedIcon(
                icon: kind.icon,
                color: kind.accent,
                background: AppColors.surface,
                size: 36,
                iconSize: 19,
                radius: 12,
              ),
              const Spacer(),
              StatusPill(status: status),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                reading == null ? '--' : kind.format(reading!.value),
                style: const TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -2.9,
                  height: 0.92,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                kind.unit,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'Ideal ${kind.idealLabel}',
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(width: 6),
              _TrendChip(kind: kind, history: history, reading: reading),
            ],
          ),
          if (showTabs) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: const Color(0xBFE5ECE0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _MetricTab(
                      label: 'Temperatura',
                      active: kind == SensorKind.temperature,
                      onTap: () => onKindChanged(SensorKind.temperature),
                    ),
                  ),
                  Expanded(
                    child: _MetricTab(
                      label: 'Humedad',
                      active: kind == SensorKind.humidity,
                      onTap: () => onKindChanged(SensorKind.humidity),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TrendChip extends StatelessWidget {
  const _TrendChip({
    required this.kind,
    required this.history,
    required this.reading,
  });

  final SensorKind kind;
  final List<SensorPoint> history;
  final SensorReading? reading;

  @override
  Widget build(BuildContext context) {
    final current = reading?.value;
    final points = filterHistory(history, ChartPeriod.day);
    final past = points.isEmpty ? null : points.first.value;
    if (current == null || past == null) {
      return const SizedBox.shrink();
    }

    final diff = current - past;
    final threshold = switch (kind) {
      SensorKind.ph => 0.04,
      SensorKind.temperature => 0.2,
      SensorKind.humidity => 0.8,
      SensorKind.tds => 8.0,
      SensorKind.waterDistance => 0.3,
    };
    final stable = diff.abs() < threshold;
    final text = stable
        ? 'Estable'
        : '${diff > 0 ? '+' : '−'}${kind.format(diff.abs())}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!stable)
            Icon(
              diff > 0
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              size: 9,
              color: AppColors.okInk,
            ),
          Text(
            text,
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w800,
              color: AppColors.okInk,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTab extends StatelessWidget {
  const _MetricTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: active
              ? const [
                  BoxShadow(
                    color: Color(0x17173B28),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: active ? AppColors.ink : AppColors.muted,
          ),
        ),
      ),
    );
  }
}

class _PlacementCard extends StatelessWidget {
  const _PlacementCard({required this.kind});

  final SensorKind kind;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEEF7F1), Color(0xFFE8F3EA)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFD7E9DA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(11),
              boxShadow: AppColors.cardShadow,
            ),
            child: const Icon(
              Icons.location_on_outlined,
              size: 17,
              color: AppColors.tealDark,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dónde colocarlo',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  kind.placement,
                  style: const TextStyle(
                    fontSize: 9,
                    height: 1.55,
                    color: Color(0xFF566F61),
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

class _RecentReadingsCard extends StatelessWidget {
  const _RecentReadingsCard({
    required this.kind,
    required this.reading,
    required this.history,
  });

  final SensorKind kind;
  final SensorReading? reading;
  final List<SensorPoint> history;

  @override
  Widget build(BuildContext context) {
    final offsets = [
      Duration.zero,
      const Duration(minutes: 30),
      const Duration(hours: 1),
      const Duration(hours: 3),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'REGISTRO',
                      style: TextStyle(
                        fontSize: 7.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                        color: AppColors.mutedLight,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Últimas lecturas',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                kind.device,
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < offsets.length; i++) ...[
            _ReadingRow(
              label: i == 0
                  ? 'Ahora'
                  : clockLabel(
                      DateTime.now().subtract(offsets[i]),
                    ),
              value: i == 0
                  ? reading
                  : _nearestPoint(
                      history,
                      DateTime.now().subtract(offsets[i]),
                    ),
              kind: kind,
            ),
            if (i != offsets.length - 1) const Divider(height: 1),
          ],
        ],
      ),
    );
  }

  SensorPoint? _nearestPoint(List<SensorPoint> points, DateTime target) {
    if (points.isEmpty) return null;
    var best = points.first;
    for (final point in points) {
      if ((point.time.difference(target)).abs() <
          (best.time.difference(target)).abs()) {
        best = point;
      }
    }
    return best;
  }
}

class _ReadingRow extends StatelessWidget {
  const _ReadingRow({
    required this.label,
    required this.value,
    required this.kind,
  });

  final String label;
  final Object? value;
  final SensorKind kind;

  @override
  Widget build(BuildContext context) {
    String formatted;
    if (value is SensorReading) {
      formatted = '${(value! as SensorReading).formatted} ${kind.unit}';
    } else if (value is SensorPoint) {
      formatted = '${kind.format((value! as SensorPoint).value)} ${kind.unit}';
    } else {
      formatted = '-- ${kind.unit}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              color: AppColors.muted,
            ),
          ),
          const Spacer(),
          Text(
            formatted,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
