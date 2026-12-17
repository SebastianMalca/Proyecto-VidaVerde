import 'package:flutter/material.dart';

import '../core/chart_period.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/sensor.dart';
import '../state/app_scope.dart';
import '../widgets/alert_tile.dart';
import '../widgets/app_card.dart';
import '../widgets/line_chart.dart';
import '../widgets/page_header.dart';
import '../widgets/period_selector.dart';
import '../widgets/range_bar.dart';
import '../widgets/status_pill.dart';
import 'alerts_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  SensorKind _kind = SensorKind.ph;
  ChartPeriod _period = ChartPeriod.week;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final snapshot = app.snapshot;
    final filtered = filterHistory(snapshot.historyOf(_kind), _period);
    final stats = HistoryStats.fromPoints(
      filtered,
      snapshot.valueOf(_kind) ?? 0,
    );
    final status = snapshot.statusOf(_kind);
    final events = app.alerts.take(3).toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 122),
        children: [
          const PageHeader(
            eyebrow: 'Historial',
            title: 'Tu sistema en el tiempo',
            subtitle: 'Tendencias y eventos de las últimas semanas',
          ),
          PeriodSelector(
            selected: _period,
            onChanged: (period) => setState(() => _period = period),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final kind in SensorKind.values) ...[
                  _KindChip(
                    kind: kind,
                    active: kind == _kind,
                    onTap: () => setState(() => _kind = kind),
                  ),
                  if (kind != SensorKind.values.last) const SizedBox(width: 7),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.fromLTRB(15, 17, 15, 14),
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
                          Text(
                            _kind.device.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 7.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                              color: AppColors.mutedLight,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _kind.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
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
                SensorLineChart(
                  kind: _kind,
                  points: snapshot.historyOf(_kind),
                  period: _period,
                ),
                ChartStats(kind: _kind, stats: stats),
              ],
            ),
          ),
          SectionHeader(
            title: 'Eventos recientes',
            padding: const EdgeInsets.fromLTRB(1, 24, 1, 13),
            actionLabel: 'Ver todo',
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AlertsScreen(),
              ),
            ),
          ),
          if (events.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 22),
              child: Text(
                'Sin eventos registrados todavía.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: AppColors.muted),
              ),
            )
          else
            for (final alert in events)
              AlertTile(
                alert: alert,
                unread: app.isUnread(alert),
                compact: true,
                onTap: () {
                  app.markAlertRead(alert.id);
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AlertsScreen(),
                    ),
                  );
                },
              ),
        ],
      ),
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip({
    required this.kind,
    required this.active,
    required this.onTap,
  });

  final SensorKind kind;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppColors.green800 : const Color(0x9EFFFFFF),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active ? AppColors.green800 : AppColors.lineStrong,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              kind.icon,
              size: 13,
              color: active ? const Color(0xFFEFFFF6) : AppColors.inkSoft,
            ),
            const SizedBox(width: 5),
            Text(
              kind.shortName,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: active ? const Color(0xFFEFFFF6) : AppColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
