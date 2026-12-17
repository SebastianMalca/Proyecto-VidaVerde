import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/sensor.dart';
import '../state/app_scope.dart';
import '../widgets/hero_card.dart';
import '../widgets/page_header.dart';
import '../widgets/round_icon_button.dart';
import '../widgets/sensor_card.dart';
import '../widgets/sensor_icon.dart';
import 'alerts_screen.dart';
import 'sensor_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenSensors});

  final VoidCallback onOpenSensors;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final snapshot = app.snapshot;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.teal,
        backgroundColor: AppColors.surface,
        onRefresh: app.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 122),
          children: [
            Row(
              children: [
                const BrandMark(),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'VidaVerde',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          height: 1.1,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Invernadero 01 · Acuaponía',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                RoundIconButton(
                  icon: Icons.notifications_none_rounded,
                  badgeCount: app.unreadCount,
                  tooltip: 'Alertas',
                  onTap: () => _openAlerts(context),
                ),
                const SizedBox(width: 9),
                const _Avatar(),
              ],
            ),
            const SizedBox(height: 20),
            if (app.error != null) ...[
              const _ErrorBanner(),
              const SizedBox(height: 12),
            ],
            HeroCard(snapshot: snapshot),
            SectionHeader(
              title: 'Sensores en vivo',
              subtitle: 'Lecturas actualizadas cada 5 segundos',
              actionLabel: 'Ver todos',
              onAction: onOpenSensors,
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = 11.0;
                final width = (constraints.maxWidth - gap) / 2;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final group in dashboardGroups)
                      SizedBox(
                        width: width,
                        child: SensorCard(
                          group: group,
                          snapshot: snapshot,
                          onTap: () => _openDetail(context, group.kinds.first),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            _CareCard(onTap: () => _openDetail(context, SensorKind.ph)),
            const SizedBox(height: 12),
            _CalmCard(onTap: () => _openAlerts(context)),
          ],
        ),
      ),
    );
  }

  void _openAlerts(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AlertsScreen()),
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

class _Avatar extends StatelessWidget {
  const _Avatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        gradient: AppColors.avatarGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40C57041),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: const Text(
        'VG',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Color(0xFFF3FFF8),
        ),
      ),
    );
  }
}

class _CareCard extends StatelessWidget {
  const _CareCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFDF8EC), Color(0xFFFBF2DE)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF1E3C5)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6E6C4),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 19,
                    color: Color(0xFFB07A20),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RECOMENDACIÓN DE CUIDADO',
                        style: TextStyle(
                          fontSize: 7.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                          color: Color(0xFFA98139),
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Retira la tapa azul del pH',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF584319),
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Antes de sumergir el PH-4502C, quita la protección '
                        'transparente de la sonda y enjuágala con agua limpia.',
                        style: TextStyle(
                          fontSize: 9.5,
                          height: 1.45,
                          color: Color(0xFF8A743F),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 27,
                  height: 27,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0x1FB07A20),
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: Color(0xFFA98139),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CalmCard extends StatelessWidget {
  const _CalmCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final active = app.alerts.where((alert) => !alert.resolved).length;
    final hasActive = active > 0;

    return InkWell(
      borderRadius: BorderRadius.circular(19),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: AppColors.line),
          boxShadow: AppColors.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 33,
              height: 33,
              decoration: BoxDecoration(
                color: hasActive ? AppColors.amberSoft : AppColors.mint,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                hasActive
                    ? Icons.notifications_active_outlined
                    : Icons.check_rounded,
                size: 16,
                color: hasActive ? AppColors.amber : AppColors.tealDark,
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
                        : 'Sin alertas activas',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Última revisión: ${timeAgo(app.snapshot.updatedAt)}',
                    style: const TextStyle(
                      fontSize: 9,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: hasActive ? AppColors.amberSoft : AppColors.mint,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                hasActive ? 'Revisar' : 'Todo bien',
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w800,
                  color: hasActive ? AppColors.warningInk : AppColors.okInk,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.redSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF2D3CF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 17,
            color: AppColors.criticalInk,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              app.error ?? 'Ocurrió un error de conexión.',
              style: const TextStyle(
                fontSize: 9.5,
                height: 1.4,
                color: AppColors.criticalInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
