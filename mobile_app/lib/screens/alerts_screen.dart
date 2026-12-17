import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/app_scope.dart';
import '../widgets/alert_tile.dart';
import '../widgets/round_icon_button.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  bool _onlyUnread = false;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final alerts = app.alerts;
    final visible = _onlyUnread
        ? alerts.where(app.isUnread).toList()
        : alerts;
    final active = alerts.where((alert) => !alert.resolved).length;
    final resolved = alerts.where((alert) => alert.resolved).length;
    final hasActive = active > 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
              child: Row(
                children: [
                  RoundIconButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.of(context).pop(),
                    tooltip: 'Volver',
                  ),
                  const Expanded(
                    child: Column(
                      children: [
                        Text(
                          'NOTIFICACIONES',
                          style: TextStyle(
                            fontSize: 7.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                            color: AppColors.mutedLight,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Centro de alertas',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      app.markAllAlertsRead();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Todas las alertas marcadas como leídas',
                          ),
                        ),
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                      child: Text(
                        'Leídas',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.green600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 36),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: hasActive
                            ? [AppColors.amberSoft, const Color(0xFFFDF8EC)]
                            : [const Color(0xFFEAF6EE), const Color(0xFFE4F2E8)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: hasActive
                            ? const Color(0xFFF0E0BC)
                            : const Color(0xFFD5E9DA),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            hasActive
                                ? Icons.warning_amber_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 19,
                            color: hasActive
                                ? AppColors.amber
                                : AppColors.tealDark,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hasActive
                                    ? '$active alerta${active == 1 ? '' : 's'} activa${active == 1 ? '' : 's'}'
                                    : 'Todo en orden',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                hasActive
                                    ? 'Revisa las lecturas que salieron del rango ideal.'
                                    : 'No hay alertas activas. $resolved eventos resueltos este mes.',
                                style: const TextStyle(
                                  fontSize: 9,
                                  height: 1.4,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _AlertChip(
                        label: 'Todas',
                        active: !_onlyUnread,
                        onTap: () => setState(() => _onlyUnread = false),
                      ),
                      const SizedBox(width: 7),
                      _AlertChip(
                        label: 'No leídas${app.unreadCount > 0 ? ' · ${app.unreadCount}' : ''}',
                        active: _onlyUnread,
                        onTap: () => setState(() => _onlyUnread = true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (visible.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 50),
                      child: Text(
                        'No tienes alertas sin leer.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 10.5, color: AppColors.muted),
                      ),
                    )
                  else
                    for (final alert in visible)
                      AlertTile(
                        alert: alert,
                        unread: app.isUnread(alert),
                        onTap: () {
                          app.markAlertRead(alert.id);
                        },
                      ),
                  const SizedBox(height: 8),
                  const Text(
                    'Las alertas se generan cuando una lectura sale del rango ideal.',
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

class _AlertChip extends StatelessWidget {
  const _AlertChip({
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
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: active ? const Color(0xFFEFFFF6) : AppColors.inkSoft,
          ),
        ),
      ),
    );
  }
}
