import 'dart:math' as math;

/// Categoría usada por los filtros de la pantalla de sensores.
enum SensorCategory {
  water,
  air,
  level;

  String get label => switch (this) {
        SensorCategory.water => 'Agua',
        SensorCategory.air => 'Aire',
        SensorCategory.level => 'Nivel',
      };
}

/// Sensores físicos del Proyecto VidaVerde.
///
/// DHT11 entrega dos métricas (temperatura y humedad), por eso se modela
/// como dos [SensorKind] que comparten el mismo dispositivo.
enum SensorKind {
  ph,
  temperature,
  humidity,
  tds,
  waterDistance;

  String get id => switch (this) {
        SensorKind.ph => 'ph',
        SensorKind.temperature => 'temperature',
        SensorKind.humidity => 'humidity',
        SensorKind.tds => 'tds',
        SensorKind.waterDistance => 'waterDistance',
      };

  /// Claves alternativas aceptadas desde Firebase.
  List<String> get aliases => switch (this) {
        SensorKind.temperature => const ['temperature', 'temp'],
        SensorKind.humidity => const ['humidity', 'hum'],
        SensorKind.waterDistance => const [
            'waterDistance',
            'waterLevel',
            'distance',
            'level',
          ],
        _ => [id],
      };

  String get name => switch (this) {
        SensorKind.ph => 'pH del agua',
        SensorKind.temperature => 'Temperatura',
        SensorKind.humidity => 'Humedad',
        SensorKind.tds => 'Sólidos disueltos',
        SensorKind.waterDistance => 'Nivel del agua',
      };

  String get shortName => switch (this) {
        SensorKind.ph => 'pH',
        SensorKind.temperature => 'Temp.',
        SensorKind.humidity => 'Humedad',
        SensorKind.tds => 'TDS',
        SensorKind.waterDistance => 'Nivel',
      };

  String get device => switch (this) {
        SensorKind.ph => 'PH-4502C',
        SensorKind.temperature || SensorKind.humidity => 'DHT11',
        SensorKind.tds => 'TDS Meter',
        SensorKind.waterDistance => 'HC-SR04',
      };

  String get metric => switch (this) {
        SensorKind.ph => 'Alcalinidad o pH',
        SensorKind.temperature => 'Temperatura del ambiente',
        SensorKind.humidity => 'Humedad relativa',
        SensorKind.tds => 'Sólidos Disueltos Totales',
        SensorKind.waterDistance => 'Distancia ultrasónica al agua',
      };

  String get unit => switch (this) {
        SensorKind.ph => 'pH',
        SensorKind.temperature => '°C',
        SensorKind.humidity => '%',
        SensorKind.tds => 'ppm',
        SensorKind.waterDistance => 'cm',
      };

  int get decimals => switch (this) {
        SensorKind.ph => 2,
        SensorKind.temperature => 1,
        SensorKind.humidity => 0,
        SensorKind.tds => 0,
        SensorKind.waterDistance => 1,
      };

  int get rangeDecimals => switch (this) {
        SensorKind.ph => 1,
        _ => decimals,
      };

  double get idealMin => switch (this) {
        SensorKind.ph => 6.5,
        SensorKind.temperature => 22,
        SensorKind.humidity => 50,
        SensorKind.tds => 300,
        SensorKind.waterDistance => 10,
      };

  double get idealMax => switch (this) {
        SensorKind.ph => 7.5,
        SensorKind.temperature => 28,
        SensorKind.humidity => 70,
        SensorKind.tds => 600,
        SensorKind.waterDistance => 30,
      };

  double get warnMin => switch (this) {
        SensorKind.ph => 6.2,
        SensorKind.temperature => 20,
        SensorKind.humidity => 40,
        SensorKind.tds => 200,
        SensorKind.waterDistance => 6,
      };

  double get warnMax => switch (this) {
        SensorKind.ph => 8.0,
        SensorKind.temperature => 30,
        SensorKind.humidity => 80,
        SensorKind.tds => 800,
        SensorKind.waterDistance => 34,
      };

  double get displayMin => switch (this) {
        SensorKind.ph => 6.0,
        SensorKind.temperature => 18,
        SensorKind.humidity => 35,
        SensorKind.tds => 180,
        SensorKind.waterDistance => 4,
      };

  double get displayMax => switch (this) {
        SensorKind.ph => 8.2,
        SensorKind.temperature => 32,
        SensorKind.humidity => 85,
        SensorKind.tds => 850,
        SensorKind.waterDistance => 38,
      };

  SensorCategory get category => switch (this) {
        SensorKind.ph || SensorKind.tds => SensorCategory.water,
        SensorKind.temperature || SensorKind.humidity => SensorCategory.air,
        SensorKind.waterDistance => SensorCategory.level,
      };

  String get placement => switch (this) {
        SensorKind.ph =>
          'Antes de colocarlo, retira la tapa transparente de la vara azul y '
              'desecha el agua que tiene adentro. Sumerge la sonda en el agua, '
              'sin mojar el conector.',
        SensorKind.temperature =>
          'Colócalo en cualquier parte del circuito. NO es sumergible. '
              'Preferiblemente ubícalo en la pecera o en la cámara de cultivo, '
              'lejos de la luz directa.',
        SensorKind.humidity =>
          'Comparte ubicación con el DHT11: en la pecera o cámara de cultivo, '
              'nunca sumergido. Busca una zona ventilada y representativa del '
              'ambiente.',
        SensorKind.tds =>
          'Colócalo en el criadero de peces. Es sumergible, pero NO sumerjas '
              'los cables: solo el sensor. Quítale la tapa negra antes de medir.',
        SensorKind.waterDistance =>
          'Fíjalo en la parte más alta del recipiente de agua y asegúrate de '
              'que no se mueva. El cono debe apuntar directo a la superficie, '
              'sin obstáculos.',
      };

  List<String> get tips => switch (this) {
        SensorKind.ph => const [
            'Calibra con soluciones buffer 4.0 y 7.0 cada 2 o 3 semanas.',
            'Enjuaga la sonda con agua limpia antes y después de cada medición.',
            'No dejes secar la punta al sol; guárdala húmeda.',
          ],
        SensorKind.temperature => const [
            'Evita exponerlo al sol directo: altera la lectura.',
            'No lo sumerjas ni lo rocíes directamente.',
            'Déjalo circular aire a su alrededor para medir el ambiente real.',
          ],
        SensorKind.humidity => const [
            'Una humedad muy alta puede favorecer hongos en las hojas.',
            'Ventila la cámara de cultivo si supera el 75 %.',
            'No coloques el sensor pegado a las paredes húmedas.',
          ],
        SensorKind.tds => const [
            'Enjuaga la punta con agua destilada después de cada uso.',
            'Si el valor sube, revisa residuos y considera un recambio de agua.',
            'No confundas TDS con turbidez: mide sales y minerales disueltos.',
          ],
        SensorKind.waterDistance => const [
            'Limpia el cono del sensor: polvo o condensación alteran la distancia.',
            'Evita objetos flotantes justo debajo del sensor.',
            'El aviso de rebalse se activa cuando el agua está a menos de 6 cm.',
          ],
      };

  String format(double value) => value.toStringAsFixed(decimals).replaceAll('.', ',');

  String formatRangeValue(double value) =>
      value.toStringAsFixed(rangeDecimals).replaceAll('.', ',');

  String get idealLabel =>
      '${formatRangeValue(idealMin)} – ${formatRangeValue(idealMax)} $unit';

  SensorStatus statusFor(double value, {bool online = true}) {
    if (!online) return SensorStatus.offline;
    if (value >= idealMin && value <= idealMax) return SensorStatus.optimal;
    if (value >= warnMin && value <= warnMax) return SensorStatus.warning;
    return SensorStatus.critical;
  }
}

enum SensorStatus {
  optimal,
  warning,
  critical,
  offline;

  String get label => switch (this) {
        SensorStatus.optimal => 'Óptimo',
        SensorStatus.warning => 'Atención',
        SensorStatus.critical => 'Crítico',
        SensorStatus.offline => 'Sin señal',
      };

  int get severity => switch (this) {
        SensorStatus.optimal => 0,
        SensorStatus.warning => 1,
        SensorStatus.critical => 2,
        SensorStatus.offline => 3,
      };
}

class SensorReading {
  const SensorReading({
    required this.kind,
    required this.value,
    required this.updatedAt,
    this.online = true,
  });

  final SensorKind kind;
  final double value;
  final DateTime updatedAt;
  final bool online;

  SensorStatus get status => kind.statusFor(value, online: online);

  String get formatted => kind.format(value);

  String get formattedWithUnit => '${kind.format(value)} ${kind.unit}';
}

class SensorPoint {
  const SensorPoint({required this.time, required this.value});

  final DateTime time;
  final double value;
}

class AlertEvent {
  const AlertEvent({
    required this.id,
    required this.kind,
    required this.title,
    required this.detail,
    required this.occurredAt,
    this.resolved = false,
    this.unread = false,
  });

  final String id;
  final SensorKind kind;
  final String title;
  final String detail;
  final DateTime occurredAt;
  final bool resolved;
  final bool unread;
}

/// Estado completo que consume la interfaz.
class SystemSnapshot {
  const SystemSnapshot({
    required this.readings,
    required this.history,
    required this.alerts,
    required this.deviceOnline,
    required this.updatedAt,
    this.deviceName = 'VidaVerde Hub',
  });

  final Map<SensorKind, SensorReading> readings;
  final Map<SensorKind, List<SensorPoint>> history;
  final List<AlertEvent> alerts;
  final bool deviceOnline;
  final DateTime updatedAt;
  final String deviceName;

  factory SystemSnapshot.empty() => SystemSnapshot(
        readings: const {},
        history: const {},
        alerts: const [],
        deviceOnline: false,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
      );

  SensorReading? readingOf(SensorKind kind) => readings[kind];

  double? valueOf(SensorKind kind) => readings[kind]?.value;

  List<SensorPoint> historyOf(SensorKind kind) => history[kind] ?? const [];

  SensorStatus statusOf(SensorKind kind) =>
      readings[kind]?.status ?? SensorStatus.offline;

  SensorStatus statusForKinds(Iterable<SensorKind> kinds) {
    var worst = SensorStatus.optimal;
    for (final kind in kinds) {
      final status = statusOf(kind);
      if (status.severity > worst.severity) worst = status;
    }
    return worst;
  }

  SensorStatus get overallStatus {
    if (readings.isEmpty || !deviceOnline) return SensorStatus.offline;
    var worst = SensorStatus.optimal;
    for (final reading in readings.values) {
      if (reading.status.severity > worst.severity) worst = reading.status;
    }
    return worst;
  }

  /// Puntaje de 0 a 100 calculado con la cercanía de cada lectura al centro
  /// de su rango ideal.
  int get qualityScore {
    if (readings.isEmpty) return 0;
    var total = 0.0;
    for (final reading in readings.values) {
      total += _scoreFor(reading);
    }
    return (total / readings.length).round();
  }

  double _scoreFor(SensorReading reading) {
    final kind = reading.kind;
    switch (reading.status) {
      case SensorStatus.optimal:
        final center = (kind.idealMin + kind.idealMax) / 2;
        final half = math.max(0.0001, (kind.idealMax - kind.idealMin) / 2);
        final deviation = (reading.value - center).abs() / half;
        return 100 - math.min(7.0, deviation * 7);
      case SensorStatus.warning:
        return 72;
      case SensorStatus.critical:
        return 36;
      case SensorStatus.offline:
        return 0;
    }
  }
}
