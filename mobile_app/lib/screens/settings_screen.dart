import 'package:flutter/material.dart';

import '../core/app_config.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/sensor.dart';
import '../state/app_scope.dart';
import '../widgets/app_card.dart';
import '../widgets/page_header.dart';
import '../widgets/sensor_icon.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _sensorAlerts = true;
  bool _overflowAlerts = true;
  bool _dailySummary = false;
  bool _autoSync = true;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final snapshot = app.snapshot;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 122),
        children: [
          const PageHeader(
            eyebrow: 'Ajustes',
            title: 'Tu sistema',
            subtitle: 'Conexión, notificaciones y dispositivos',
          ),
          if (app.startupNotice != null) ...[
            _NoticeBanner(message: app.startupNotice!),
            const SizedBox(height: 12),
          ],
          _DeviceCard(snapshot: snapshot),
          const SizedBox(height: 20),
          const _GroupTitle('Backend'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                const _SettingRow(
                  icon: Icons.local_fire_department_outlined,
                  color: AppColors.tealDark,
                  background: AppColors.mint,
                  title: 'Firebase Realtime Database',
                  subtitle: 'Nodo ${AppConfig.databaseRoot} · sincronización',
                  trailing: _MiniPill(
                    label: AppConfig.useFirebase ? 'Conectado' : 'Modo demo',
                    color: AppConfig.useFirebase
                        ? AppColors.okInk
                        : AppColors.warningInk,
                    background: AppConfig.useFirebase
                        ? AppColors.mint
                        : AppColors.amberSoft,
                  ),
                ),
                const Divider(height: 1),
                _SettingRow(
                  icon: Icons.sync_rounded,
                  color: const Color(0xFF23877A),
                  background: const Color(0xFFE2F5F1),
                  title: 'Sincronización automática',
                  subtitle: 'Los datos se envían cada 5 segundos',
                  trailing: _AppSwitch(
                    value: _autoSync,
                    onChanged: (value) => setState(() => _autoSync = value),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _GroupTitle('Notificaciones'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SettingRow(
                  icon: Icons.notifications_none_rounded,
                  color: AppColors.warningInk,
                  background: AppColors.amberSoft,
                  title: 'Alertas de sensores',
                  subtitle: 'Valores fuera del rango ideal',
                  trailing: _AppSwitch(
                    value: _sensorAlerts,
                    onChanged: (value) => setState(() => _sensorAlerts = value),
                  ),
                ),
                const Divider(height: 1),
                _SettingRow(
                  icon: Icons.waves_rounded,
                  color: const Color(0xFF3B80B8),
                  background: AppColors.blueSoft,
                  title: 'Riesgo de rebalse',
                  subtitle: 'Aviso cuando el agua sube demasiado',
                  trailing: _AppSwitch(
                    value: _overflowAlerts,
                    onChanged: (value) =>
                        setState(() => _overflowAlerts = value),
                  ),
                ),
                const Divider(height: 1),
                _SettingRow(
                  icon: Icons.wb_sunny_outlined,
                  color: const Color(0xFFC66A45),
                  background: AppColors.coralSoft,
                  title: 'Resumen diario',
                  subtitle: 'Cada mañana a las 08:00',
                  trailing: _AppSwitch(
                    value: _dailySummary,
                    onChanged: (value) => setState(() => _dailySummary = value),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _GroupTitle('Rangos ideales configurados'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final kind in SensorKind.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            kind.name,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.inkSoft,
                            ),
                          ),
                        ),
                        Text(
                          kind.idealLabel,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          const Text(
            'VidaVerde · versión 1.0.0\nHecho para el Proyecto VidaVerde',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 8.5,
              height: 1.5,
              color: AppColors.mutedLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({required this.snapshot});

  final SystemSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final online = snapshot.deviceOnline;
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF4FBF6), AppColors.surface],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              const TintedIcon(
                icon: Icons.memory_rounded,
                color: AppColors.tealDark,
                background: AppColors.mint,
                size: 42,
                iconSize: 20,
                radius: 14,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DISPOSITIVO PRINCIPAL',
                      style: TextStyle(
                        fontSize: 7.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                        color: AppColors.mutedLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      snapshot.deviceName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'ESP32 · Invernadero 01',
                      style: TextStyle(
                        fontSize: 8.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              _MiniPill(
                label: online ? 'En línea' : 'Sin señal',
                color: online ? AppColors.okInk : AppColors.criticalInk,
                background: online ? AppColors.mint : AppColors.redSoft,
                dot: true,
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              _DeviceMetric(label: 'Señal', value: online ? 'Excelente' : '--'),
              const _DeviceMetric(label: 'Batería', value: '82 %'),
              _DeviceMetric(
                label: 'Última sinc.',
                value: timeAgo(snapshot.updatedAt),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeviceMetric extends StatelessWidget {
  const _DeviceMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 7.5,
              fontWeight: FontWeight.w700,
              color: AppColors.mutedLight,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 3, bottom: 7),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 8.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: AppColors.mutedLight,
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      child: Row(
        children: [
          TintedIcon(
            icon: icon,
            color: color,
            background: background,
            size: 34,
            iconSize: 17,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 8.5,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }
}

class _AppSwitch extends StatelessWidget {
  const _AppSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: 0.72,
      alignment: Alignment.centerRight,
      child: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.teal,
        activeTrackColor: AppColors.mintDeep,
        inactiveThumbColor: Colors.white,
        inactiveTrackColor: const Color(0xFFDFE6DC),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  const _MiniPill({
    required this.label,
    required this.color,
    required this.background,
    this.dot = false,
  });

  final String label;
  final Color color;
  final Color background;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.amberSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0E0BC)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 17,
            color: AppColors.warningInk,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 9.5,
                height: 1.4,
                color: Color(0xFF7B5B1E),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
