import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/sensor.dart';
import '../state/app_scope.dart';
import '../widgets/page_header.dart';
import '../widgets/round_icon_button.dart';
import '../widgets/sensor_icon.dart';
import '../widgets/status_pill.dart';
import 'sensor_detail_screen.dart';

class SensorsScreen extends StatefulWidget {
  const SensorsScreen({super.key});

  @override
  State<SensorsScreen> createState() => _SensorsScreenState();
}

class _SensorsScreenState extends State<SensorsScreen> {
  SensorCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final snapshot = app.snapshot;
    final kinds = SensorKind.values
        .where((kind) => _filter == null || kind.category == _filter)
        .toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 122),
        children: [
          PageHeader(
            eyebrow: 'Sensores',
            title: 'Todo lo que mide',
            subtitle: '4 dispositivos · 5 lecturas en tiempo real',
            trailing: RoundIconButton(
              icon: Icons.refresh_rounded,
              tooltip: 'Actualizar',
              onTap: () async {
                await app.refresh();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Lecturas actualizadas')),
                );
              },
            ),
          ),
          SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              children: [
                _FilterChip(
                  label: 'Todos',
                  active: _filter == null,
                  onTap: () => setState(() => _filter = null),
                ),
                for (final category in SensorCategory.values) ...[
                  const SizedBox(width: 7),
                  _FilterChip(
                    label: category.label,
                    active: _filter == category,
                    onTap: () => setState(() => _filter = category),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 15),
          for (final kind in kinds) ...[
            _SensorRow(
              kind: kind,
              snapshot: snapshot,
              onTap: () => _openDetail(context, kind),
            ),
            if (kind != kinds.last) const SizedBox(height: 9),
          ],
          if (kinds.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Text(
                'No hay sensores en esta categoría.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceSoft,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.lineStrong),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.tealDark,
                  ),
                ),
                SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Un sensor, una función',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'El DHT11 no es sumergible. El TDS, el pH y el '
                        'ultrasónico sí van en contacto con el agua, pero solo '
                        'la sonda.',
                        style: TextStyle(
                          fontSize: 9.5,
                          height: 1.5,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openDetail(BuildContext context, SensorKind kind) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SensorDetailScreen(initialKind: kind),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppColors.green800 : const Color(0x9EFFFFFF),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active ? AppColors.green800 : AppColors.lineStrong,
          ),
          boxShadow: active
              ? const [
                  BoxShadow(
                    color: Color(0x33174D37),
                    blurRadius: 12,
                    offset: Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: active ? const Color(0xFFEFFFF6) : AppColors.inkSoft,
          ),
        ),
      ),
    );
  }
}

class _SensorRow extends StatelessWidget {
  const _SensorRow({
    required this.kind,
    required this.snapshot,
    required this.onTap,
  });

  final SensorKind kind;
  final SystemSnapshot snapshot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = snapshot.statusOf(kind);
    final reading = snapshot.readingOf(kind);

    return InkWell(
      borderRadius: BorderRadius.circular(19),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: AppColors.line),
          boxShadow: AppColors.cardShadow,
        ),
        child: Row(
          children: [
            SensorIcon(kind: kind, size: 38, iconSize: 18, radius: 13),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kind.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.15,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${kind.device} · lectura en vivo',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedLight,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: reading == null ? '--' : kind.format(reading.value),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: AppColors.ink,
                        ),
                      ),
                      TextSpan(
                        text: ' ${kind.unit}',
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  status.label,
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    color: status.foreground,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            SoftDot(status: status),
          ],
        ),
      ),
    );
  }
}
