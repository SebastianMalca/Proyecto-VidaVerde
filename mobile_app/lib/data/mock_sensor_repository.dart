import 'dart:async';
import 'dart:math' as math;

import '../core/app_config.dart';
import '../models/sensor.dart';
import 'sensor_repository.dart';

/// Repositorio de demostración: genera lecturas realistas cada 5 segundos
/// y 30 días de historial para que todas las pantallas se puedan probar
/// sin configurar Firebase.
class MockSensorRepository implements SensorRepository {
  MockSensorRepository() {
    _seedHistory();
    _latest = _buildSnapshot(DateTime.now());
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _tick());
  }

  final _controller = StreamController<SystemSnapshot>.broadcast();
  final _random = math.Random();
  final Map<SensorKind, double> _values = {
    SensorKind.ph: 7.12,
    SensorKind.temperature: 24.6,
    SensorKind.humidity: 63,
    SensorKind.tds: 486,
    SensorKind.waterDistance: 18.4,
  };
  final Map<SensorKind, List<SensorPoint>> _history = {};
  final Map<SensorKind, double> _steps = {
    SensorKind.ph: 0.028,
    SensorKind.temperature: 0.12,
    SensorKind.humidity: 0.5,
    SensorKind.tds: 5,
    SensorKind.waterDistance: 0.15,
  };

  late SystemSnapshot _latest;
  Timer? _timer;

  SystemSnapshot get current => _latest;

  @override
  Stream<SystemSnapshot> watchSystem() async* {
    yield _latest;
    yield* _controller.stream;
  }

  @override
  Future<void> refresh() async => _tick();

  @override
  void dispose() {
    _timer?.cancel();
    _controller.close();
  }

  void _seedHistory() {
    final now = DateTime.now();
    const stepMinutes = 30;
    const days = 30;
    const count = days * 24 * 60 ~/ stepMinutes;

    for (final kind in SensorKind.values) {
      final dailyAmplitude = switch (kind) {
        SensorKind.ph => 0.13,
        SensorKind.temperature => 1.1,
        SensorKind.humidity => 4.5,
        SensorKind.tds => 32.0,
        SensorKind.waterDistance => 0.9,
      };
      final weeklyAmplitude = switch (kind) {
        SensorKind.ph => 0.07,
        SensorKind.temperature => 0.6,
        SensorKind.humidity => 3.2,
        SensorKind.tds => 24.0,
        SensorKind.waterDistance => 0.7,
      };
      final noise = switch (kind) {
        SensorKind.ph => 0.025,
        SensorKind.temperature => 0.16,
        SensorKind.humidity => 0.7,
        SensorKind.tds => 5.0,
        SensorKind.waterDistance => 0.12,
      };
      final mid = (kind.idealMin + kind.idealMax) / 2;
      final base = _values[kind]!;
      final warningSpan = kind.warnMax - kind.warnMin;
      final lower = kind.warnMin + warningSpan * 0.15;
      final upper = kind.warnMax - warningSpan * 0.15;
      final points = <SensorPoint>[];

      for (var i = count; i >= 0; i--) {
        final time = now.subtract(Duration(minutes: i * stepMinutes));
        final daily = math.sin((i / 48) * math.pi * 2) * dailyAmplitude;
        final weekly = math.sin((i / (48 * 7)) * math.pi * 2 + 0.7) * weeklyAmplitude;
        final randomNoise = (_random.nextDouble() - 0.5) * 2 * noise;
        var value = mid + (base - mid) * 0.75 + daily + weekly + randomNoise;
        value = value.clamp(lower, upper).toDouble();
        points.add(SensorPoint(time: time, value: value));
      }

      points[points.length - 1] = SensorPoint(time: now, value: base);
      _history[kind] = points;
    }
  }

  void _tick() {
    final now = DateTime.now();
    for (final kind in SensorKind.values) {
      final base = switch (kind) {
        SensorKind.ph => 7.12,
        SensorKind.temperature => 24.6,
        SensorKind.humidity => 63.0,
        SensorKind.tds => 486.0,
        SensorKind.waterDistance => 18.4,
      };
      final step = _steps[kind]!;
      final current = _values[kind]!;
      var next = current +
          (base - current) * 0.14 +
          (_random.nextDouble() - 0.5) * 2 * step;
      final idealSpan = kind.idealMax - kind.idealMin;
      next = next
          .clamp(
            kind.idealMin + idealSpan * 0.06,
            kind.idealMax - idealSpan * 0.06,
          )
          .toDouble();
      _values[kind] = next;

      final points = _history.putIfAbsent(kind, () => <SensorPoint>[]);
      points.add(SensorPoint(time: now, value: next));
      if (points.length > 12000) {
        points.removeRange(0, 2000);
      }
    }

    _latest = _buildSnapshot(now);
    if (!_controller.isClosed) {
      _controller.add(_latest);
    }
  }

  SystemSnapshot _buildSnapshot(DateTime now) {
    final readings = <SensorKind, SensorReading>{
      for (final kind in SensorKind.values)
        kind: SensorReading(
          kind: kind,
          value: _values[kind]!,
          updatedAt: now,
        ),
    };

    return SystemSnapshot(
      readings: readings,
      history: _history,
      alerts: _demoAlerts(now),
      deviceOnline: true,
      updatedAt: now,
      deviceName: AppConfig.deviceName,
    );
  }

  List<AlertEvent> _demoAlerts(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final threeDaysAgo = today.subtract(const Duration(days: 3));

    return [
      AlertEvent(
        id: 'level-low',
        kind: SensorKind.waterDistance,
        title: 'Nivel de agua bajo',
        detail:
            'El HC-SR04 registró 33,8 cm al agua. Se repuso el tanque y la '
            'lectura volvió al rango ideal.',
        occurredAt: today.add(const Duration(hours: 8, minutes: 12)),
        resolved: true,
        unread: true,
      ),
      AlertEvent(
        id: 'ph-high',
        kind: SensorKind.ph,
        title: 'pH ligeramente alto',
        detail:
            'La lectura llegó a 7,78 pH. Se ajustó con agua de reposición; '
            'ahora el sistema está estable.',
        occurredAt: yesterday.add(const Duration(hours: 19, minutes: 40)),
        resolved: true,
      ),
      AlertEvent(
        id: 'tds-high',
        kind: SensorKind.tds,
        title: 'Sólidos disueltos elevados',
        detail:
            'El TDS marcó 812 ppm después de la alimentación. Se hizo un '
            'recambio parcial del 15 %.',
        occurredAt: threeDaysAgo.add(const Duration(hours: 11, minutes: 5)),
        resolved: true,
      ),
    ];
  }
}
