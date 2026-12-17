import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/sensor.dart';

class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.snapshot});

  final SystemSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final score = snapshot.qualityScore;
    final status = snapshot.overallStatus;
    final statusLabel = switch (status) {
      SensorStatus.optimal => 'Sistema estable',
      SensorStatus.warning => 'Requiere atención',
      SensorStatus.critical => 'Revisión urgente',
      SensorStatus.offline => 'Dispositivo sin señal',
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.heroGradient,
          boxShadow: [
            BoxShadow(
              color: Color(0x3D164B34),
              blurRadius: 36,
              offset: Offset(0, 18),
            ),
          ],
        ),
        child: Stack(
          children: [
            const Positioned(
              right: -92,
              top: -118,
              child: _DecorativeCircle(size: 240),
            ),
            const Positioned(
              right: -140,
              top: -158,
              child: _DecorativeCircle(size: 320),
            ),
            Positioned(
              right: -40,
              bottom: -90,
              child: Container(
                width: 170,
                height: 170,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0x408AECC5), Colors.transparent],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(21, 22, 21, 17),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'CALIDAD DEL AGUA',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.55,
                                color: Color(0xAADBFFEB),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '$score',
                                  style: const TextStyle(
                                    fontSize: 53,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -3.1,
                                    height: 0.92,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                const Text(
                                  '/100',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0x8CDBFFEB),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _HeroStatus(status: status, label: statusLabel),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      ScoreRing(score: score, status: status),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.only(top: 13),
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Color(0x1AFFFFFF)),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.wifi_rounded,
                          size: 11,
                          color: Color(0xB3DEFFEE),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${snapshot.readings.length} sensores activos',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xB3DEFFEE),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 1,
                          height: 11,
                          color: const Color(0x1FFFFFFF),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.refresh_rounded,
                          size: 10,
                          color: Color(0xB3DEFFEE),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          timeAgo(snapshot.updatedAt),
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xB3DEFFEE),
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
      ),
    );
  }
}

class _DecorativeCircle extends StatelessWidget {
  const _DecorativeCircle({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0x14FFFFFF)),
        ),
      ),
    );
  }
}

class _HeroStatus extends StatelessWidget {
  const _HeroStatus({required this.status, required this.label});

  final SensorStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 4, 9, 4),
      decoration: BoxDecoration(
        color: const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0x1AFFFFFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: status.dot,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: status.dot.withOpacity(0.5),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFFCCF7DF),
            ),
          ),
        ],
      ),
    );
  }
}

class ScoreRing extends StatelessWidget {
  const ScoreRing({super.key, required this.score, required this.status});

  final int score;
  final SensorStatus status;

  @override
  Widget build(BuildContext context) {
    final ringColor = switch (status) {
      SensorStatus.optimal => const Color(0xFF8CE8BB),
      SensorStatus.warning => const Color(0xFFF0C675),
      SensorStatus.critical => const Color(0xFFF39A8F),
      SensorStatus.offline => const Color(0xFF9AAA9F),
    };

    return SizedBox(
      width: 92,
      height: 92,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 92,
            height: 92,
            child: CircularProgressIndicator(
              value: score / 100,
              strokeWidth: 7,
              strokeCap: StrokeCap.round,
              backgroundColor: const Color(0x1FFFFFFF),
              valueColor: AlwaysStoppedAnimation<Color>(ringColor),
            ),
          ),
          Container(
            width: 78,
            height: 78,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1D5A40), Color(0xFF164631)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x26000000),
                  blurRadius: 12,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  status == SensorStatus.offline
                      ? Icons.wifi_off_rounded
                      : Icons.wifi_rounded,
                  size: 21,
                  color: const Color(0xFFD5FFE8),
                ),
                const SizedBox(height: 3),
                Text(
                  status == SensorStatus.offline ? 'SIN SEÑAL' : 'EN LÍNEA',
                  style: const TextStyle(
                    fontSize: 6.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: Color(0x99D5FFE8),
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
